#!/usr/bin/env python3
import http.server
import json
import os
import re
import signal
import sys
import threading
import time
import urllib.error
import urllib.request
HOME_DIR = os.path.expanduser("~")
DEFAULT_ENV_PATH = os.path.join(HOME_DIR, ".config", "agy-ckey-proxy", "env")
DEFAULT_CACHE_PATH = os.path.join(HOME_DIR, ".config", "agy-ckey-proxy", "deals_cache.json")
DEFAULT_UPSTREAM_BASE = "https://api.xah.io"
DEFAULT_HOST = "127.0.0.1"
DEFAULT_PORT = 18789
STRIP_SCHEMA_KEYS = {
    "$schema",
    "additionalProperties",
    "exclusiveMinimum",
    "exclusiveMaximum",
    "propertyNames",
    "examples",
    "$id",
    "$defs",
}
START_TIME = time.time()
STATS_LOCK = threading.Lock()
STATS = {
    "requests_total": 0,
    "requests_ok": 0,
    "requests_error": 0,
    "total_cost_vnd": 0.0,
    "cached_tokens_total": 0,
    "prompt_tokens_total": 0,
    "output_tokens_total": 0,
    "by_model": {},
    "last_error": "",
}
def load_env_file(env_path):
    values = {}
    if not os.path.isfile(env_path):
        return values
    with open(env_path, "r", encoding="utf-8") as handle:
        for raw_line in handle:
            line = raw_line.strip()
            if not line or line.startswith("#") or "=" not in line:
                continue
            key, value = line.split("=", 1)
            key = key.strip()
            value = value.strip()
            if len(value) >= 2 and value[0] == value[-1] and value[0] in ("'", '"'):
                value = value[1:-1]
            values[key] = value
    return values
def resolve_config():
    file_values = load_env_file(DEFAULT_ENV_PATH)
    api_key = os.environ.get("CKEY_API_KEY", "").strip() or file_values.get("CKEY_API_KEY", "").strip()
    upstream = os.environ.get("CKEY_UPSTREAM_BASE", "").strip() or file_values.get("CKEY_UPSTREAM_BASE", "").strip() or DEFAULT_UPSTREAM_BASE
    host = os.environ.get("AGY_CKEY_PROXY_HOST", "").strip() or file_values.get("AGY_CKEY_PROXY_HOST", "").strip() or DEFAULT_HOST
    port_str = os.environ.get("AGY_CKEY_PROXY_PORT", "").strip() or file_values.get("AGY_CKEY_PROXY_PORT", "").strip() or str(DEFAULT_PORT)
    return api_key, upstream.rstrip("/"), host, int(port_str)
def sanitize_json_schema(node):
    if isinstance(node, list):
        return [sanitize_json_schema(item) for item in node]
    if not isinstance(node, dict):
        return node
    cleaned = {}
    for key, value in node.items():
        if key in STRIP_SCHEMA_KEYS:
            continue
        if key == "const":
            cleaned["enum"] = [value]
            continue
        if key == "type" and isinstance(value, list):
            non_null = [item for item in value if item != "null"]
            cleaned["type"] = non_null[0] if non_null else "string"
            if "null" in value:
                cleaned["nullable"] = True
            continue
        cleaned[key] = sanitize_json_schema(value)
    return cleaned
def normalize_path(raw_path):
    match = re.match(r"^(/v1beta/models/)https?:/+[^/]+/models/(.+)$", raw_path)
    if match:
        return match.group(1) + match.group(2)
    return raw_path
def normalize_gemini_payload(payload):
    if not isinstance(payload, dict):
        return payload
    tools = payload.get("tools")
    if isinstance(tools, list):
        for group in tools:
            if isinstance(group, dict) and isinstance(group.get("functionDeclarations"), list):
                for decl in group["functionDeclarations"]:
                    if not isinstance(decl, dict):
                        continue
                    if "parametersJsonSchema" in decl and "parameters" not in decl:
                        decl["parameters"] = sanitize_json_schema(decl.pop("parametersJsonSchema"))
                    elif "parameters" in decl:
                        decl["parameters"] = sanitize_json_schema(decl["parameters"])
    contents = payload.get("contents")
    if isinstance(contents, list):
        for item in contents:
            if not isinstance(item, dict):
                continue
            parts = item.get("parts")
            if isinstance(parts, list):
                if any(isinstance(part, dict) and "functionResponse" in part for part in parts):
                    item["role"] = "user"
                if len(parts) > 1:
                    filtered_parts = [part for part in parts if not (isinstance(part, dict) and list(part.keys()) == ["text"] and part.get("text") == "")]
                    if filtered_parts:
                        item["parts"] = filtered_parts
    generation_config = payload.get("generationConfig")
    if isinstance(generation_config, dict):
        max_tokens = generation_config.get("maxOutputTokens")
        if isinstance(max_tokens, int) and max_tokens > 65536:
            generation_config["maxOutputTokens"] = 65536
    return payload
def extract_model_from_path(path):
    match = re.match(r"^/v1beta/models/([^:?]+)", path)
    return match.group(1) if match else "unknown"
def record_usage(model_name, usage_obj):
    if not isinstance(usage_obj, dict):
        return
    prompt_tokens = int(usage_obj.get("promptTokenCount") or 0)
    output_tokens = int(usage_obj.get("candidatesTokenCount") or 0)
    cached_tokens = int(usage_obj.get("cachedContentTokenCount") or 0)
    x_ckey = usage_obj.get("x_ckey") or {}
    cost = float(x_ckey.get("cost") or 0.0)
    with STATS_LOCK:
        STATS["total_cost_vnd"] = round(STATS["total_cost_vnd"] + cost, 4)
        STATS["prompt_tokens_total"] += prompt_tokens
        STATS["output_tokens_total"] += output_tokens
        STATS["cached_tokens_total"] += cached_tokens
        entry = STATS["by_model"].setdefault(model_name, {"requests": 0, "cost_vnd": 0.0, "cached_tokens": 0})
        entry["requests"] += 1
        entry["cost_vnd"] = round(entry["cost_vnd"] + cost, 4)
        entry["cached_tokens"] += cached_tokens
class ProxyHTTPServer(http.server.ThreadingHTTPServer):
    allow_reuse_address = True
    daemon_threads = True
class ProxyRequestHandler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    def log_message(self, format_str, *args):
        return
    def send_json(self, status_code, payload):
        encoded = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        self.close_connection = True
        self.send_response(status_code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(encoded)))
        self.send_header("Connection", "close")
        self.end_headers()
        self.wfile.write(encoded)
    def do_GET(self):
        if self.path == "/health":
            self.send_json(200, {
                "status": "ok",
                "upstream": self.server.upstream_base,
                "uptime_seconds": round(time.time() - START_TIME, 2),
                "pid": os.getpid(),
            })
            return
        if self.path == "/stats":
            with STATS_LOCK:
                snapshot = json.loads(json.dumps(STATS))
            snapshot["uptime_seconds"] = round(time.time() - START_TIME, 2)
            self.send_json(200, snapshot)
            return
        if self.path.startswith("/v1beta/models"):
            models_list = []
            if os.path.isfile(DEFAULT_CACHE_PATH):
                try:
                    with open(DEFAULT_CACHE_PATH, "r", encoding="utf-8") as handle:
                        cache = json.load(handle)
                    for item in cache.get("selected_models", []):
                        model_id = item.get("id", "")
                        if model_id:
                            models_list.append({
                                "name": f"models/{model_id}",
                                "displayName": model_id,
                                "inputTokenLimit": int(item.get("context") or 128000),
                                "outputTokenLimit": 65536,
                                "supportedGenerationMethods": ["generateContent", "streamGenerateContent"],
                            })
                except Exception:
                    models_list = []
            self.send_json(200, {"models": models_list})
            return
        self.send_json(404, {"error": {"message": "Not found"}})
    def do_POST(self):
        length = int(self.headers.get("Content-Length", "0"))
        raw_body = self.rfile.read(length) if length > 0 else b"{}"
        clean_path = normalize_path(self.path)
        if ":countTokens" in clean_path:
            self.send_json(200, {"totalTokens": max(1, len(raw_body) // 4)})
            return
        with STATS_LOCK:
            STATS["requests_total"] += 1
        incoming_key = self.headers.get("x-goog-api-key", "").strip()
        bearer_key = incoming_key if incoming_key.startswith("sk-") else self.server.api_key
        if not bearer_key:
            with STATS_LOCK:
                STATS["requests_error"] += 1
                STATS["last_error"] = "Missing CKEY_API_KEY"
            self.send_json(401, {"error": {"message": "CKEY_API_KEY is not configured"}})
            return
        try:
            payload = normalize_gemini_payload(json.loads(raw_body.decode("utf-8")))
        except Exception as err:
            with STATS_LOCK:
                STATS["requests_error"] += 1
                STATS["last_error"] = f"Invalid JSON request: {err}"
            self.send_json(400, {"error": {"message": f"Invalid JSON: {err}"}})
            return
        model_name = extract_model_from_path(clean_path)
        upstream_url = self.server.upstream_base + clean_path
        is_stream = ":streamGenerateContent" in clean_path
        response, error_code, error_body = self.forward_request(upstream_url, bearer_key, payload)
        if response is None and error_code == 400:
            err_text = error_body.decode("utf-8", "replace").lower()
            if any(token in err_text for token in ("thinking", "thinkingconfig", "thinkingbudget")):
                gen_cfg = payload.get("generationConfig")
                if isinstance(gen_cfg, dict) and "thinkingConfig" in gen_cfg:
                    gen_cfg.pop("thinkingConfig", None)
                    response, error_code, error_body = self.forward_request(upstream_url, bearer_key, payload)
        if response is None:
            with STATS_LOCK:
                STATS["requests_error"] += 1
                STATS["last_error"] = f"HTTP {error_code} on {model_name}"
            self.close_connection = True
            self.send_response(error_code if error_code > 0 else 502)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Content-Length", str(len(error_body)))
            self.send_header("Connection", "close")
            self.end_headers()
            try:
                self.wfile.write(error_body)
            except (BrokenPipeError, ConnectionResetError):
                pass
            return
        try:
            self.close_connection = True
            if is_stream:
                self.send_response(response.status)
                self.send_header("Content-Type", response.headers.get("Content-Type", "text/event-stream"))
                self.send_header("Cache-Control", "no-cache")
                self.send_header("Transfer-Encoding", "chunked")
                self.send_header("Connection", "close")
                self.end_headers()
                last_usage = None
                while True:
                    line = response.readline()
                    if not line:
                        break
                    if line.startswith(b"data: "):
                        try:
                            chunk_obj = json.loads(line[6:].decode("utf-8", "replace"))
                            if isinstance(chunk_obj, dict) and "usageMetadata" in chunk_obj:
                                last_usage = chunk_obj["usageMetadata"]
                        except Exception:
                            pass
                    self.wfile.write(f"{len(line):x}\r\n".encode("ascii") + line + b"\r\n")
                    self.wfile.flush()
                self.wfile.write(b"0\r\n\r\n")
                self.wfile.flush()
                if last_usage:
                    record_usage(model_name, last_usage)
            else:
                body_bytes = response.read()
                try:
                    resp_obj = json.loads(body_bytes.decode("utf-8", "replace"))
                    if isinstance(resp_obj, dict) and "usageMetadata" in resp_obj:
                        record_usage(model_name, resp_obj["usageMetadata"])
                except Exception:
                    pass
                self.send_response(response.status)
                self.send_header("Content-Type", response.headers.get("Content-Type", "application/json"))
                self.send_header("Content-Length", str(len(body_bytes)))
                self.send_header("Connection", "close")
                self.end_headers()
                self.wfile.write(body_bytes)
            with STATS_LOCK:
                STATS["requests_ok"] += 1
        except (BrokenPipeError, ConnectionResetError):
            pass
        finally:
            response.close()
    def forward_request(self, upstream_url, bearer_key, payload):
        encoded_body = json.dumps(payload, ensure_ascii=False).encode("utf-8")
        request = urllib.request.Request(
            upstream_url,
            data=encoded_body,
            method="POST",
            headers={
                "Authorization": f"Bearer {bearer_key}",
                "Content-Type": "application/json",
                "Accept": "text/event-stream",
                "Accept-Encoding": "identity",
                "User-Agent": "agy-ckey-proxy/1.0",
            },
        )
        try:
            response = urllib.request.urlopen(request, timeout=180)
            return response, response.status, b""
        except urllib.error.HTTPError as err:
            return None, err.code, err.read()
        except Exception as err:
            msg = json.dumps({"error": {"message": f"Upstream connection error: {err}"}}).encode("utf-8")
            return None, 502, msg
def main():
    api_key, upstream_base, host, port = resolve_config()
    if host not in ("127.0.0.1", "localhost"):
        print("ERROR: Proxy must bind to loopback only.", file=sys.stderr)
        return 1
    server = ProxyHTTPServer((host, port), ProxyRequestHandler)
    server.api_key = api_key
    server.upstream_base = upstream_base
    def handle_signal(signum, frame):
        threading.Thread(target=server.shutdown, daemon=True).start()
    signal.signal(signal.SIGTERM, handle_signal)
    signal.signal(signal.SIGINT, handle_signal)
    print(f"agy-ckey-proxy listening on http://{host}:{port} -> {upstream_base}", flush=True)
    try:
        server.serve_forever()
    finally:
        server.server_close()
    return 0
if __name__ == "__main__":
    sys.exit(main())