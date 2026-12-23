#!/usr/bin/env python3
import argparse
import email.utils
import http.client
import http.server
import json
import os
import random
import re
import signal
import socket
import ssl
import sys
import threading
import time
import urllib.error
import urllib.parse
import urllib.request
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)
import agy_providers
DEFAULT_ENV_PATH = agy_providers.get_provider_paths("vilao")["env_file"]
DEFAULT_CACHE_PATH = agy_providers.get_provider_paths("vilao")["cache_file"]
DEFAULT_UPSTREAM_BASE = "https://api.vilao.ai"
DEFAULT_HOST = "127.0.0.1"
DEFAULT_PORT = 18789
DEFAULT_UPSTREAM_TIMEOUT = 300
DEFAULT_MAX_OUTPUT_TOKENS = 65536
DEFAULT_COOLDOWN_SECONDS = 60
DEFAULT_MAX_RETRY_WAIT = 45
DEFAULT_RETRY_DEADLINE_SECONDS = 10
DEFAULT_MIN_INTERVAL_MS = 0
MAX_400_STRIP_DEPTH = 4
RETRYABLE_STATUS_CODES = {429, 502, 503, 504}
TRANSIENT_BACKOFF_SECONDS = (1.5, 3.5)
RATE_LIMIT_BACKOFF_SECONDS = (4.0, 10.0, 20.0)
MAX_RECENT_ERRORS = 20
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
    "requests_retried": 0,
    "retry_deadline_exceeded": 0,
    "rate_limit_waits": 0,
    "sse_comments_filtered": 0,
    "streams_truncated": 0,
    "openai_translations": 0,
    "total_cost_vnd": 0.0,
    "cached_tokens_total": 0,
    "prompt_tokens_total": 0,
    "output_tokens_total": 0,
    "by_model": {},
    "alias_routes": {},
    "failover_routes": {},
    "last_error": "",
    "recent_errors": [],
}
CATALOG_CACHE_LOCK = threading.Lock()
CATALOG_CACHE = {
    "path": "",
    "mtime": -1.0,
    "lite": "",
    "flash": "",
    "pro": "",
    "selected_models": [],
    "model_map": {},
}
COOLDOWN_LOCK = threading.Lock()
MODEL_COOLDOWNS = {}
PACING_LOCK = threading.Lock()
MODEL_LAST_REQUEST = {}
UPSTREAM_POOL_LOCK = threading.Lock()
UPSTREAM_IDLE_POOL = {}
def parse_upstream_origin(upstream_base):
    parsed = urllib.parse.urlsplit(upstream_base)
    scheme = (parsed.scheme or "https").lower()
    host = parsed.hostname or ""
    port = parsed.port or (443 if scheme == "https" else 80)
    return scheme, host, port
def build_upstream_ssl_context():
    return ssl.create_default_context()
class PooledUpstreamResponse:
    def __init__(self, connection, response, origin_key):
        self.connection = connection
        self.response = response
        self.origin_key = origin_key
        self.status = response.status
        self.headers = response.headers
        self.closed = False
    def read(self, amount=None):
        try:
            if amount is None:
                return self.response.read()
            return self.response.read(amount)
        except Exception:
            self.discard()
            raise
    def readline(self, limit=-1):
        try:
            return self.response.readline(limit)
        except Exception:
            self.discard()
            raise
    def discard(self):
        if self.closed:
            return
        self.closed = True
        try:
            self.connection.close()
        except Exception:
            pass
    def close(self):
        if self.closed:
            return
        self.closed = True
        should_reuse = False
        try:
            should_reuse = (not getattr(self.response, "will_close", True)) and bool(self.response.isclosed())
        except Exception:
            should_reuse = False
        try:
            self.response.close()
        except Exception:
            should_reuse = False
        if should_reuse:
            release_upstream_connection(self.origin_key, self.connection)
        else:
            try:
                self.connection.close()
            except Exception:
                pass
def create_upstream_connection(origin_key, timeout=DEFAULT_UPSTREAM_TIMEOUT):
    scheme, host, port = parse_upstream_origin(origin_key)
    if scheme == "https":
        return http.client.HTTPSConnection(host, port, timeout=timeout, context=build_upstream_ssl_context())
    return http.client.HTTPConnection(host, port, timeout=timeout)
def acquire_upstream_connection(origin_key, timeout=DEFAULT_UPSTREAM_TIMEOUT):
    while True:
        connection = None
        with UPSTREAM_POOL_LOCK:
            pooled = UPSTREAM_IDLE_POOL.get(origin_key) or []
            if pooled:
                connection = pooled.pop()
        if connection is None:
            return create_upstream_connection(origin_key, timeout), False
        if upstream_connection_is_alive(connection):
            connection.timeout = timeout
            try:
                if connection.sock is not None:
                    connection.sock.settimeout(timeout)
                return connection, True
            except OSError:
                pass
        try:
            connection.close()
        except Exception:
            pass
def upstream_connection_is_alive(connection):
    sock = getattr(connection, "sock", None)
    return sock is not None
def release_upstream_connection(origin_key, connection):
    if not upstream_connection_is_alive(connection):
        try:
            connection.close()
        except Exception:
            pass
        return
    with UPSTREAM_POOL_LOCK:
        pooled = UPSTREAM_IDLE_POOL.setdefault(origin_key, [])
        if len(pooled) < 4:
            pooled.append(connection)
            return
    try:
        connection.close()
    except Exception:
        pass
def discard_upstream_pool():
    with UPSTREAM_POOL_LOCK:
        pooled = list(UPSTREAM_IDLE_POOL.values())
        UPSTREAM_IDLE_POOL.clear()
    for connections in pooled:
        for connection in connections:
            try:
                connection.close()
            except Exception:
                pass
def parse_bool_flag(raw_value, default_value):
    text = str(raw_value or "").strip().lower()
    if not text:
        return default_value
    if text in ("0", "false", "no", "off"):
        return False
    if text in ("1", "true", "yes", "on"):
        return True
    return default_value
def strict_stream_termination_enabled(server=None):
    env_raw = os.environ.get("AGY_STRICT_STREAM_TERMINATION", "").strip()
    if env_raw:
        return parse_bool_flag(env_raw, True)
    if server is not None and hasattr(server, "strict_stream_termination"):
        return bool(server.strict_stream_termination)
    return True
def parse_clamped_int(raw_value, default_value, min_value, max_value):
    try:
        parsed = int(str(raw_value or "").strip())
    except ValueError:
        return default_value
    return min(max(parsed, min_value), max_value)
def normalize_upstream_root(raw_url):
    return agy_providers.normalize_upstream_root(raw_url, DEFAULT_UPSTREAM_BASE)
def resolve_config(provider_id="vilao", env_file="", cache_file="", cli_overrides=None):
    providers = agy_providers.load_all_providers()
    manifest = providers.get(provider_id) or agy_providers.normalize_manifest({}, provider_id)
    paths = agy_providers.get_provider_paths(provider_id)
    effective_env = env_file or paths["env_file"]
    effective_cache = cache_file or paths["cache_file"]
    resolved = agy_providers.resolve_provider_env(manifest, effective_env)
    overrides = cli_overrides or {}
    protocol = str(overrides.get("protocol") or resolved["protocol"] or "auto").lower()
    if protocol not in ("auto", "openai", "gemini"):
        protocol = "auto"
    host = str(overrides.get("host") or resolved["proxy_host"] or DEFAULT_HOST)
    port_raw = overrides.get("port") or resolved["proxy_port"] or str(DEFAULT_PORT)
    upstream_raw = overrides.get("upstream") or resolved["upstream_base"] or DEFAULT_UPSTREAM_BASE
    chat_path = str(overrides.get("chat_path") or manifest.get("chat_path") or "/v1/chat/completions").strip()
    if chat_path and not chat_path.startswith("/"):
        chat_path = "/" + chat_path
    return {
        "provider_id": provider_id,
        "api_key": resolved["api_key"],
        "upstream_base": normalize_upstream_root(upstream_raw),
        "upstream_protocol": protocol,
        "chat_path": chat_path,
        "auth_header": str(overrides.get("auth_header") or manifest.get("auth_header") or "Authorization").strip(),
        "auth_prefix": str(overrides.get("auth_prefix") if "auth_prefix" in overrides else manifest.get("auth_prefix", "Bearer ")),
        "extra_headers": overrides.get("extra_headers") if isinstance(overrides.get("extra_headers"), dict) else dict(manifest.get("extra_headers") or {}),
        "cache_path": effective_cache,
        "host": host,
        "port": parse_clamped_int(port_raw, DEFAULT_PORT, 1024, 65535),
        "max_output_tokens": parse_clamped_int(resolved["max_output_tokens"], DEFAULT_MAX_OUTPUT_TOKENS, 1024, 131072),
        "upstream_timeout": parse_clamped_int(resolved["upstream_timeout"], DEFAULT_UPSTREAM_TIMEOUT, 30, 900),
        "failover_enabled": parse_bool_flag(resolved["failover"], True),
        "fallback_models": agy_providers.parse_config_list(resolved.get("fallback_models", "")),
        "cooldown_seconds": parse_clamped_int(resolved["cooldown_seconds"], DEFAULT_COOLDOWN_SECONDS, 5, 300),
        "max_retry_wait": parse_clamped_int(resolved["max_retry_wait"], DEFAULT_MAX_RETRY_WAIT, 5, 120),
        "retry_deadline_seconds": parse_clamped_int(resolved["retry_deadline_seconds"], DEFAULT_RETRY_DEADLINE_SECONDS, 0, 120),
        "strict_stream_termination": parse_bool_flag(resolved["strict_stream_termination"], True),
        "min_interval_ms": parse_clamped_int(resolved["min_interval_ms"], DEFAULT_MIN_INTERVAL_MS, 0, 10000),
        "reasoning_effort": str(overrides.get("reasoning_effort") or resolved.get("reasoning_effort") or "").strip().lower(),
        "tier_lite_model": str(resolved.get("tier_lite_model") or "").strip(),
        "tier_flash_model": str(resolved.get("tier_flash_model") or "").strip(),
        "tier_pro_model": str(resolved.get("tier_pro_model") or "").strip(),
    }
def coerce_max_output_tokens(value, max_cap=DEFAULT_MAX_OUTPUT_TOKENS):
    try:
        return min(max(int(value), 1), int(max_cap))
    except (TypeError, ValueError):
        return None
def read_request_body(handler, max_bytes=64 * 1024 * 1024):
    transfer_encoding = str(handler.headers.get("Transfer-Encoding", "")).lower()
    if "chunked" in transfer_encoding:
        body = bytearray()
        while True:
            size_line = handler.rfile.readline(65537)
            if not size_line:
                break
            size_token = size_line.split(b";", 1)[0].strip()
            try:
                chunk_size = int(size_token, 16)
            except ValueError:
                raise ValueError(f"invalid chunk size: {size_token[:20]!r}")
            if chunk_size == 0:
                while True:
                    trailer = handler.rfile.readline(65537)
                    if trailer in (b"\r\n", b"\n", b""):
                        break
                break
            if len(body) + chunk_size > max_bytes:
                raise ValueError("request body too large")
            remaining = chunk_size
            while remaining > 0:
                block = handler.rfile.read(remaining)
                if not block:
                    raise ValueError("truncated chunked request body")
                body.extend(block)
                remaining -= len(block)
            handler.rfile.read(2)
        return bytes(body)
    raw_length = str(handler.headers.get("Content-Length", "")).strip()
    if not raw_length:
        return b"{}"
    try:
        length = int(raw_length)
    except ValueError:
        raise ValueError(f"invalid Content-Length: {raw_length[:20]!r}")
    if length <= 0:
        return b"{}"
    if length > max_bytes:
        raise ValueError("request body too large")
    return handler.rfile.read(length)
def infer_family_from_id(model_id):
    lowered = str(model_id or "").lower()
    if "hy4" in lowered or "hunyuan" in lowered:
        return "hunyuan"
    for family in ("claude", "deepseek", "gemini", "gpt", "o1", "o3", "o4", "qwen", "glm", "kimi", "grok"):
        if family in lowered:
            return family
    return "other"
def load_catalog_snapshot(server=None):
    cache_path = getattr(server, "cache_path", "") or DEFAULT_CACHE_PATH
    with CATALOG_CACHE_LOCK:
        try:
            mtime = os.path.getmtime(cache_path)
        except OSError:
            return dict(CATALOG_CACHE) if CATALOG_CACHE.get("path") == cache_path else {"selected_models": [], "model_map": {}, "lite": "", "flash": "", "pro": ""}
        if mtime == CATALOG_CACHE["mtime"] and CATALOG_CACHE["path"] == cache_path:
            return dict(CATALOG_CACHE)
        selected_models = []
        model_map = {}
        flash_candidate = ""
        pro_candidate = ""
        first_text_id = ""
        last_text_id = ""
        try:
            with open(cache_path, "r", encoding="utf-8") as handle:
                cache = json.load(handle)
            selected_models = cache.get("selected_models", []) or []
            for item in selected_models:
                model_id = str(item.get("id") or "").strip()
                if not model_id:
                    continue
                model_map[model_id] = item
                is_active_text = (item.get("active", True) is not False) and (item.get("model_type", "text") in ("", "text"))
                if not is_active_text:
                    continue
                if not first_text_id:
                    first_text_id = model_id
                last_text_id = model_id
                lowered = model_id.lower()
                if not flash_candidate and any(tok in lowered for tok in ("flash", "lite", "mini", "haiku", "fable")):
                    flash_candidate = model_id
                if not pro_candidate and any(tok in lowered for tok in ("opus", "sonnet", "neon", "carbon", "pro")):
                    pro_candidate = model_id
            if not flash_candidate:
                flash_candidate = first_text_id or (str(selected_models[0].get("id") or "").strip() if selected_models else "")
            if not pro_candidate:
                pro_candidate = flash_candidate or last_text_id or (str(selected_models[-1].get("id") or "").strip() if selected_models else "")
        except Exception:
            pass
        CATALOG_CACHE["path"] = cache_path
        CATALOG_CACHE["mtime"] = mtime
        CATALOG_CACHE["lite"] = flash_candidate
        CATALOG_CACHE["flash"] = flash_candidate
        CATALOG_CACHE["pro"] = pro_candidate
        CATALOG_CACHE["selected_models"] = selected_models
        CATALOG_CACHE["model_map"] = model_map
        return dict(CATALOG_CACHE)
def resolve_alias_for_tier(tier, server):
    tier_overrides = {
        "lite": getattr(server, "tier_lite_model", ""),
        "flash": getattr(server, "tier_flash_model", ""),
        "pro": getattr(server, "tier_pro_model", ""),
    }
    explicit = str(tier_overrides.get(tier) or "").strip()
    if explicit and not is_unsafe_model_id(explicit):
        return explicit
    return load_catalog_snapshot(server).get(tier, "")
def is_unsafe_model_id(model_id):
    if not model_id:
        return True
    if ".." in model_id or model_id.startswith("/"):
        return True
    return any(ord(char) < 32 or ord(char) == 127 for char in model_id)
def resolve_request_route(clean_path, server):
    match = re.match(r"^(/v1beta/models/)([^:?]+)(.*)$", clean_path)
    if not match:
        return clean_path, "", ""
    prefix, raw_model, suffix = match.groups()
    decoded_model = urllib.parse.unquote(raw_model)
    if is_unsafe_model_id(decoded_model):
        return clean_path, "", ""
    snapshot = load_catalog_snapshot(server)
    if decoded_model in snapshot.get("model_map", {}) or "/" in decoded_model:
        return f"{prefix}{raw_model}{suffix}", decoded_model, ""
    lowered = decoded_model.lower()
    if lowered in ("lite", "flash", "pro") or lowered.startswith("gemini-"):
        if "lite" in lowered:
            tier = "lite"
        elif "flash" in lowered:
            tier = "flash"
        else:
            tier = "pro"
        resolved_model = resolve_alias_for_tier(tier, server)
        if not resolved_model:
            fallback_model = next(iter(snapshot.get("model_map", {})), "")
            print(f"[agy-proxy] WARNING alias tier={tier} requested={decoded_model} catalog=none using={fallback_model or '<none>'}", file=sys.stderr, flush=True)
            resolved_model = fallback_model
        if resolved_model:
            return f"{prefix}{resolved_model}{suffix}", resolved_model, decoded_model
    return clean_path, decoded_model, ""
def resolve_upstream_protocol(model_name, server):
    if server.upstream_protocol in ("openai", "gemini"):
        return server.upstream_protocol
    snapshot = load_catalog_snapshot(server)
    entry = snapshot.get("model_map", {}).get(model_name, {})
    endpoint_types = [str(item).strip().lower() for item in (entry.get("supported_endpoint_types") or [])]
    if "gemini" in endpoint_types:
        return "gemini"
    if "openai" in endpoint_types:
        return "openai"
    lowered_base = server.upstream_base.lower()
    if "generativelanguage.googleapis.com" in lowered_base:
        return "gemini"
    return "openai"
def replace_model_in_path(clean_path, new_model):
    match = re.match(r"^(/v1beta/models/)([^:?]+)(.*)$", clean_path)
    if not match:
        return clean_path
    return f"{match.group(1)}{new_model}{match.group(3)}"
def build_failover_candidates(primary_model, server, original_alias=""):
    if not primary_model:
        return []
    candidates = [primary_model]
    if not getattr(server, "failover_enabled", True):
        return candidates
    seen = {primary_model}
    explicit_fallbacks = list(getattr(server, "fallback_models", []) or [])
    for candidate in explicit_fallbacks:
        cleaned = str(candidate or "").strip()
        if cleaned and not is_unsafe_model_id(cleaned) and cleaned not in seen:
            seen.add(cleaned)
            candidates.append(cleaned)
    if not explicit_fallbacks and original_alias:
        snapshot = load_catalog_snapshot(server)
        primary_family = infer_family_from_id(primary_model)
        same_family = []
        other_models = []
        for item in snapshot.get("selected_models", []):
            model_id = str(item.get("id") or "").strip()
            is_active_text = (item.get("active", True) is not False) and (item.get("model_type", "text") in ("", "text"))
            if not model_id or model_id in seen or not is_active_text or is_unsafe_model_id(model_id):
                continue
            if infer_family_from_id(model_id) == primary_family:
                same_family.append(model_id)
            else:
                other_models.append(model_id)
        for model_id in (same_family + other_models)[:3]:
            seen.add(model_id)
            candidates.append(model_id)
    return candidates
def get_cooldown_remaining(model_name, now_ts=None):
    current_ts = time.time() if now_ts is None else now_ts
    with COOLDOWN_LOCK:
        until_ts = MODEL_COOLDOWNS.get(model_name, 0.0)
        if until_ts <= current_ts:
            MODEL_COOLDOWNS.pop(model_name, None)
            return 0.0
        return until_ts - current_ts
def set_model_cooldown(model_name, duration_seconds):
    if not model_name or duration_seconds <= 0:
        return
    until_ts = time.time() + float(duration_seconds)
    with COOLDOWN_LOCK:
        existing = MODEL_COOLDOWNS.get(model_name, 0.0)
        if until_ts > existing:
            MODEL_COOLDOWNS[model_name] = until_ts
def clear_model_cooldown(model_name):
    if not model_name:
        return
    with COOLDOWN_LOCK:
        MODEL_COOLDOWNS.pop(model_name, None)
def get_active_cooldowns():
    current_ts = time.time()
    active = {}
    with COOLDOWN_LOCK:
        expired = []
        for model_name, until_ts in MODEL_COOLDOWNS.items():
            remaining = until_ts - current_ts
            if remaining > 0.0:
                active[model_name] = round(remaining, 1)
            else:
                expired.append(model_name)
        for model_name in expired:
            MODEL_COOLDOWNS.pop(model_name, None)
    return active
def pace_model_request(model_name, min_interval_ms):
    if not model_name or min_interval_ms <= 0:
        return
    interval_seconds = float(min_interval_ms) / 1000.0
    wait_seconds = 0.0
    with PACING_LOCK:
        now_ts = time.time()
        last_ts = MODEL_LAST_REQUEST.get(model_name, 0.0)
        scheduled_ts = max(now_ts, last_ts + interval_seconds)
        wait_seconds = scheduled_ts - now_ts
        MODEL_LAST_REQUEST[model_name] = scheduled_ts
    if wait_seconds > 0.0:
        time.sleep(wait_seconds)
def parse_retry_after_header(headers):
    if not headers:
        return 0.0
    raw_value = headers.get("Retry-After")
    if not raw_value:
        return 0.0
    text = str(raw_value).strip()
    try:
        return min(120.0, max(0.0, float(text)))
    except ValueError:
        pass
    try:
        parsed_dt = email.utils.parsedate_to_datetime(text)
        if parsed_dt is not None:
            delta = parsed_dt.timestamp() - time.time()
            return min(120.0, max(0.0, delta))
    except Exception:
        pass
    return 0.0
def sanitize_error_text(text, active_secret=""):
    redacted = str(text or "")
    if active_secret:
        redacted = redacted.replace(active_secret, "REDACTED_KEY")
    redacted = re.sub(r"(?:sk|gsk|nvapi|AIza)[A-Za-z0-9._-]+", "REDACTED_KEY", redacted)
    collapsed = re.sub(r"\s+", " ", redacted).strip()
    return collapsed[:240]
def record_error(model_name, status_code, detail, original_model="", active_secret=""):
    timestamp = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
    message = sanitize_error_text(detail, active_secret)
    entry = {
        "timestamp": timestamp,
        "model": model_name,
        "original_model": original_model,
        "status": status_code,
        "message": message,
    }
    with STATS_LOCK:
        STATS["last_error"] = f"HTTP {status_code} on {model_name}: {message}" if message else f"HTTP {status_code} on {model_name}"
        STATS["recent_errors"].append(entry)
        if len(STATS["recent_errors"]) > MAX_RECENT_ERRORS:
            STATS["recent_errors"] = STATS["recent_errors"][-MAX_RECENT_ERRORS:]
    print(f"[agy-proxy] {timestamp} HTTP {status_code} model={model_name} orig={original_model or '-'} msg={message}", file=sys.stderr, flush=True)
def record_failover_event(from_model, to_model, reason, active_secret=""):
    timestamp = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
    route_key = f"{from_model} -> {to_model}"
    with STATS_LOCK:
        STATS["failover_routes"][route_key] = STATS["failover_routes"].get(route_key, 0) + 1
    print(f"[agy-proxy] {timestamp} FAILOVER {route_key} reason={sanitize_error_text(reason, active_secret)}", file=sys.stderr, flush=True)
def sanitize_json_schema(node, allow_nullable=True):
    if isinstance(node, list):
        return [sanitize_json_schema(item, allow_nullable=allow_nullable) for item in node]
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
            if allow_nullable:
                non_null = [item for item in value if item != "null"]
                cleaned["type"] = non_null[0] if non_null else "string"
                if "null" in value:
                    cleaned["nullable"] = True
            else:
                cleaned["type"] = value
            continue
        cleaned[key] = sanitize_json_schema(value, allow_nullable=allow_nullable)
    return cleaned
def sanitize_openai_schema(schema):
    cleaned = sanitize_json_schema(schema, allow_nullable=False)
    if not isinstance(cleaned, dict):
        return {"type": "object", "properties": {}}
    if "type" not in cleaned and "anyOf" not in cleaned and "oneOf" not in cleaned:
        cleaned["type"] = "object"
    if cleaned.get("type") == "object" and "properties" not in cleaned:
        cleaned["properties"] = {}
    return cleaned
def sanitize_cross_model_payload(payload):
    if not isinstance(payload, dict):
        return payload
    cleaned = json.loads(json.dumps(payload))
    contents = cleaned.get("contents")
    if not isinstance(contents, list):
        return cleaned
    for item in contents:
        if not isinstance(item, dict):
            continue
        parts = item.get("parts")
        if not isinstance(parts, list) or not parts:
            continue
        non_thought_parts = []
        fallback_text_parts = []
        for part in parts:
            if not isinstance(part, dict):
                non_thought_parts.append(part)
                continue
            part.pop("thoughtSignature", None)
            part.pop("thought_signature", None)
            if part.get("thought") is True:
                text_val = part.get("text")
                if isinstance(text_val, str) and text_val.strip():
                    fallback_text_parts.append({"text": text_val})
                continue
            non_thought_parts.append(part)
        if non_thought_parts:
            item["parts"] = non_thought_parts
        elif fallback_text_parts:
            item["parts"] = fallback_text_parts[:1]
    return cleaned
def normalize_path(raw_path):
    match = re.match(r"^(/v1beta/models/)https?:/+[^/]+/models/(.+)$", raw_path)
    if match:
        return match.group(1) + match.group(2)
    return raw_path
def normalize_gemini_payload(payload, max_output_cap=DEFAULT_MAX_OUTPUT_TOKENS):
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
        if isinstance(max_tokens, int) and max_tokens > max_output_cap:
            generation_config["maxOutputTokens"] = max_output_cap
        if "responseJsonSchema" in generation_config and "responseSchema" not in generation_config:
            generation_config["responseSchema"] = sanitize_json_schema(generation_config.pop("responseJsonSchema"))
        elif "responseSchema" in generation_config:
            generation_config["responseSchema"] = sanitize_json_schema(generation_config["responseSchema"])
    return payload
def map_thinking_to_reasoning_effort(gen_cfg, configured_effort=""):
    configured = str(configured_effort or "").strip().lower()
    if configured == "off":
        return ""
    if configured in ("none", "minimal", "low", "medium", "high", "xhigh"):
        return configured
    if not isinstance(gen_cfg, dict):
        return ""
    thinking_cfg = gen_cfg.get("thinkingConfig")
    if not isinstance(thinking_cfg, dict):
        return ""
    level = str(thinking_cfg.get("thinkingLevel") or "").strip().lower()
    if level in ("none", "minimal", "low", "medium", "high", "xhigh"):
        return level
    raw_budget = thinking_cfg.get("thinkingBudget")
    if raw_budget is not None:
        try:
            budget = int(raw_budget)
        except (TypeError, ValueError):
            budget = -1
        if budget > 8192:
            return "high"
        if budget > 2048:
            return "medium"
        if budget > 0:
            return "low"
    return ""
def extract_text_from_parts(parts):
    chunks = []
    if not isinstance(parts, list):
        return ""
    for part in parts:
        if not isinstance(part, dict):
            continue
        if part.get("thought") is True:
            continue
        text_val = part.get("text")
        if isinstance(text_val, str) and text_val:
            chunks.append(text_val)
    return "\n".join(chunks)
def serialize_function_response(resp_body):
    if isinstance(resp_body, str):
        return resp_body
    if isinstance(resp_body, dict):
        if set(resp_body.keys()) == {"output"} and isinstance(resp_body["output"], str):
            return resp_body["output"]
        return json.dumps(resp_body, ensure_ascii=False)
    return json.dumps({"result": resp_body}, ensure_ascii=False)
def gemini_to_openai_request(payload, model_name, is_stream, include_stream_options=True, max_output_cap=DEFAULT_MAX_OUTPUT_TOKENS, reasoning_effort=""):
    messages = []
    sys_instr = payload.get("systemInstruction")
    if isinstance(sys_instr, dict):
        sys_text = extract_text_from_parts(sys_instr.get("parts"))
        if sys_text.strip():
            messages.append({"role": "system", "content": sys_text})
    contents = payload.get("contents") or []
    call_counter = 0
    pending_call_ids = []
    for item in contents:
        if not isinstance(item, dict):
            continue
        parts = item.get("parts") or []
        if not isinstance(parts, list) or not parts:
            continue
        role = str(item.get("role") or "user").lower()
        has_func_resp = any(isinstance(part, dict) and "functionResponse" in part for part in parts)
        if has_func_resp or role in ("tool", "function"):
            trailing_texts = []
            for part in parts:
                if not isinstance(part, dict):
                    continue
                if "functionResponse" in part:
                    fr = part.get("functionResponse") or {}
                    fr_id = str(fr.get("id") or "").strip()
                    if not fr_id:
                        fr_id = pending_call_ids.pop(0) if pending_call_ids else f"call_auto_{call_counter}"
                        call_counter += 1
                    elif fr_id in pending_call_ids:
                        pending_call_ids.remove(fr_id)
                    messages.append({
                        "role": "tool",
                        "tool_call_id": fr_id,
                        "content": serialize_function_response(fr.get("response")),
                    })
                elif isinstance(part.get("text"), str) and part["text"].strip():
                    trailing_texts.append(part["text"])
            if trailing_texts:
                messages.append({"role": "user", "content": "\n".join(trailing_texts)})
            continue
        if role in ("model", "assistant"):
            assistant_texts = []
            tool_calls = []
            for part in parts:
                if not isinstance(part, dict):
                    continue
                if "functionCall" in part:
                    fc = part.get("functionCall") or {}
                    call_id = str(fc.get("id") or "").strip()
                    if not call_id:
                        call_id = f"call_auto_{call_counter}"
                        call_counter += 1
                    pending_call_ids.append(call_id)
                    args_obj = fc.get("args")
                    if args_obj is None:
                        args_str = "{}"
                    elif isinstance(args_obj, str):
                        args_str = args_obj
                    else:
                        args_str = json.dumps(args_obj, ensure_ascii=False)
                    tool_calls.append({
                        "id": call_id,
                        "type": "function",
                        "function": {
                            "name": str(fc.get("name") or ""),
                            "arguments": args_str,
                        },
                    })
                elif part.get("thought") is True:
                    continue
                elif isinstance(part.get("text"), str) and part["text"]:
                    assistant_texts.append(part["text"])
            if assistant_texts or tool_calls:
                msg = {"role": "assistant"}
                if assistant_texts:
                    msg["content"] = "\n".join(assistant_texts)
                else:
                    msg["content"] = None
                if tool_calls:
                    msg["tool_calls"] = tool_calls
                messages.append(msg)
            continue
        user_text_parts = []
        multimodal_parts = []
        has_media = False
        for part in parts:
            if not isinstance(part, dict):
                continue
            if "inlineData" in part and isinstance(part["inlineData"], dict):
                inline = part["inlineData"]
                mime = str(inline.get("mimeType") or "image/png")
                b64 = str(inline.get("data") or "")
                if b64:
                    if mime.startswith("image/"):
                        has_media = True
                        multimodal_parts.append({"type": "image_url", "image_url": {"url": f"data:{mime};base64,{b64}"}})
                    else:
                        label = f"[Attached binary data: {mime}, base64_length={len(b64)}]"
                        user_text_parts.append(label)
                        multimodal_parts.append({"type": "text", "text": label})
            elif "fileData" in part and isinstance(part["fileData"], dict):
                uri = str(part["fileData"].get("fileUri") or "")
                mime = str(part["fileData"].get("mimeType") or "")
                if uri:
                    label = f"[File reference ({mime}): {uri}]"
                    user_text_parts.append(label)
                    multimodal_parts.append({"type": "text", "text": label})
            elif isinstance(part.get("text"), str) and part["text"]:
                user_text_parts.append(part["text"])
                multimodal_parts.append({"type": "text", "text": part["text"]})
        if has_media and multimodal_parts:
            messages.append({"role": "user", "content": multimodal_parts})
        elif user_text_parts:
            messages.append({"role": "user", "content": "\n".join(user_text_parts)})
    if not messages:
        messages.append({"role": "user", "content": ""})
    openai_body = {
        "model": model_name,
        "messages": messages,
        "stream": bool(is_stream),
    }
    if is_stream and include_stream_options:
        openai_body["stream_options"] = {"include_usage": True}
    openai_tools = []
    for group in payload.get("tools") or []:
        if not isinstance(group, dict):
            continue
        for decl in group.get("functionDeclarations") or []:
            if not isinstance(decl, dict):
                continue
            fn_name = str(decl.get("name") or "").strip()
            if not fn_name:
                continue
            raw_schema = decl.get("parameters") if "parameters" in decl else decl.get("parametersJsonSchema")
            openai_tools.append({
                "type": "function",
                "function": {
                    "name": fn_name,
                    "description": str(decl.get("description") or ""),
                    "parameters": sanitize_openai_schema(raw_schema),
                },
            })
    if openai_tools:
        openai_body["tools"] = openai_tools
        tool_cfg = (payload.get("toolConfig") or {}).get("functionCallingConfig") or {}
        mode = str(tool_cfg.get("mode") or "").upper()
        allowed = tool_cfg.get("allowedFunctionNames") or []
        if mode == "NONE":
            openai_body["tool_choice"] = "none"
        elif mode == "ANY":
            if isinstance(allowed, list) and len(allowed) == 1:
                openai_body["tool_choice"] = {"type": "function", "function": {"name": str(allowed[0])}}
            else:
                openai_body["tool_choice"] = "required"
        elif mode == "AUTO":
            openai_body["tool_choice"] = "auto"
    gen_cfg = payload.get("generationConfig")
    if isinstance(gen_cfg, dict):
        if "temperature" in gen_cfg:
            openai_body["temperature"] = gen_cfg["temperature"]
        if "topP" in gen_cfg:
            openai_body["top_p"] = gen_cfg["topP"]
        if "maxOutputTokens" in gen_cfg:
            coerced_max_tokens = coerce_max_output_tokens(gen_cfg["maxOutputTokens"], max_cap=max_output_cap)
            if coerced_max_tokens is not None:
                openai_body["max_tokens"] = coerced_max_tokens
        mapped_effort = map_thinking_to_reasoning_effort(gen_cfg, reasoning_effort)
        if mapped_effort:
            openai_body["reasoning_effort"] = mapped_effort
        if isinstance(gen_cfg.get("stopSequences"), list) and gen_cfg["stopSequences"]:
            openai_body["stop"] = gen_cfg["stopSequences"]
        if gen_cfg.get("responseMimeType") == "application/json":
            if isinstance(gen_cfg.get("responseSchema"), dict):
                openai_body["response_format"] = {
                    "type": "json_schema",
                    "json_schema": {
                        "name": "structured_output",
                        "schema": sanitize_openai_schema(gen_cfg["responseSchema"]),
                    },
                }
            else:
                openai_body["response_format"] = {"type": "json_object"}
    elif reasoning_effort and str(reasoning_effort).strip().lower() not in ("", "auto", "off"):
        mapped_effort = map_thinking_to_reasoning_effort({}, reasoning_effort)
        if mapped_effort:
            openai_body["reasoning_effort"] = mapped_effort
    return openai_body
def map_openai_finish_reason(reason):
    lowered = str(reason or "").strip().lower()
    if lowered == "length":
        return "MAX_TOKENS"
    if lowered == "content_filter":
        return "SAFETY"
    return "STOP"
def convert_openai_usage_to_gemini(usage):
    if not isinstance(usage, dict):
        return None
    prompt_tokens = int(usage.get("prompt_tokens") or 0)
    completion_tokens = int(usage.get("completion_tokens") or 0)
    total_tokens = int(usage.get("total_tokens") or (prompt_tokens + completion_tokens))
    prompt_details = usage.get("prompt_tokens_details")
    if not isinstance(prompt_details, dict):
        prompt_details = {}
    cached_tokens = int(prompt_details.get("cached_tokens") or usage.get("prompt_cache_hit_tokens") or 0)
    comp_details = usage.get("completion_tokens_details")
    if not isinstance(comp_details, dict):
        comp_details = {}
    reasoning_tokens = int(comp_details.get("reasoning_tokens") or 0)
    meta = {
        "promptTokenCount": prompt_tokens,
        "candidatesTokenCount": completion_tokens,
        "totalTokenCount": total_tokens,
    }
    if cached_tokens > 0:
        meta["cachedContentTokenCount"] = cached_tokens
    if reasoning_tokens > 0:
        meta["thoughtsTokenCount"] = reasoning_tokens
    return meta
def parse_tool_arguments(raw_args):
    text = str(raw_args or "").strip()
    if not text:
        return {}
    try:
        parsed = json.loads(text)
        return parsed if isinstance(parsed, dict) else {"value": parsed}
    except Exception:
        return {"raw": text}
def convert_openai_response_to_gemini(resp_obj):
    if not isinstance(resp_obj, dict):
        return resp_obj
    if "candidates" in resp_obj:
        return resp_obj
    choices = resp_obj.get("choices") or []
    parts = []
    finish_reason = "STOP"
    if choices and isinstance(choices[0], dict):
        choice = choices[0]
        finish_reason = map_openai_finish_reason(choice.get("finish_reason"))
        msg = choice.get("message") or {}
        reasoning = msg.get("reasoning_content") or msg.get("reasoning")
        if isinstance(reasoning, str) and reasoning:
            parts.append({"text": reasoning, "thought": True})
        content_val = msg.get("content")
        if isinstance(content_val, str) and content_val:
            parts.append({"text": content_val})
        for tc in msg.get("tool_calls") or []:
            if not isinstance(tc, dict):
                continue
            fn = tc.get("function") or {}
            fn_name = str(fn.get("name") or "").strip()
            if not fn_name:
                continue
            fc_obj = {
                "name": fn_name,
                "args": parse_tool_arguments(fn.get("arguments")),
            }
            if tc.get("id"):
                fc_obj["id"] = str(tc["id"])
            parts.append({"functionCall": fc_obj})
    if not parts:
        parts.append({"text": ""})
    result = {
        "candidates": [{
            "content": {"role": "model", "parts": parts},
            "finishReason": finish_reason,
            "index": 0,
        }]
    }
    usage_meta = convert_openai_usage_to_gemini(resp_obj.get("usage"))
    if usage_meta:
        result["usageMetadata"] = usage_meta
    return result
def record_usage(model_name, usage_obj):
    if not isinstance(usage_obj, dict):
        return
    prompt_tokens = int(usage_obj.get("promptTokenCount") or 0)
    output_tokens = int(usage_obj.get("candidatesTokenCount") or 0)
    cached_tokens = int(usage_obj.get("cachedContentTokenCount") or 0)
    with STATS_LOCK:
        STATS["prompt_tokens_total"] += prompt_tokens
        STATS["output_tokens_total"] += output_tokens
        STATS["cached_tokens_total"] += cached_tokens
        entry = STATS["by_model"].setdefault(model_name, {"requests": 0, "cost_vnd": 0.0, "cached_tokens": 0})
        entry["requests"] += 1
        entry["cached_tokens"] += cached_tokens
class ProxyHTTPServer(http.server.ThreadingHTTPServer):
    allow_reuse_address = True
    daemon_threads = True
    provider_id = "vilao"
    api_key = ""
    upstream_base = DEFAULT_UPSTREAM_BASE
    upstream_protocol = "auto"
    cache_path = DEFAULT_CACHE_PATH
    chat_path = "/v1/chat/completions"
    auth_header = "Authorization"
    auth_prefix = "Bearer "
    extra_headers = {}
    upstream_timeout = DEFAULT_UPSTREAM_TIMEOUT
    max_output_tokens = DEFAULT_MAX_OUTPUT_TOKENS
    failover_enabled = True
    fallback_models = []
    cooldown_seconds = DEFAULT_COOLDOWN_SECONDS
    max_retry_wait = DEFAULT_MAX_RETRY_WAIT
    retry_deadline_seconds = DEFAULT_RETRY_DEADLINE_SECONDS
    strict_stream_termination = True
    min_interval_ms = DEFAULT_MIN_INTERVAL_MS
    reasoning_effort = ""
    tier_lite_model = ""
    tier_flash_model = ""
    tier_pro_model = ""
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
    def write_chunk(self, payload_bytes):
        self.wfile.write(f"{len(payload_bytes):x}\r\n".encode("ascii") + payload_bytes + b"\r\n")
        self.wfile.flush()
    def stream_openai_to_gemini_sse(self, response, served_model):
        self.send_response(response.status)
        self.send_header("Content-Type", "text/event-stream; charset=utf-8")
        self.send_header("Cache-Control", "no-cache")
        self.send_header("Transfer-Encoding", "chunked")
        self.send_header("Connection", "close")
        self.end_headers()
        tool_buffers = {}
        pending_finish = ""
        last_usage_meta = None
        emitted_any_part = False
        filtered_comments = 0
        final_emitted = False
        upstream_completed = False
        stream_read_failed = ""
        def build_pending_tool_parts():
            assembled = []
            for idx in sorted(tool_buffers.keys()):
                buf = tool_buffers[idx]
                fn_name = buf.get("name", "").strip()
                if not fn_name:
                    continue
                fc_obj = {
                    "name": fn_name,
                    "args": parse_tool_arguments(buf.get("arguments", "")),
                }
                if buf.get("id"):
                    fc_obj["id"] = buf["id"]
                assembled.append({"functionCall": fc_obj})
            tool_buffers.clear()
            return assembled
        def emit_gemini_event(event_obj):
            line = ("data: " + json.dumps(event_obj, ensure_ascii=False) + "\n\n").encode("utf-8")
            self.write_chunk(line)
        def emit_terminal_event():
            nonlocal final_emitted, emitted_any_part
            if final_emitted:
                return
            parts = build_pending_tool_parts()
            if not parts and not emitted_any_part:
                parts = [{"text": ""}]
            event_obj = {
                "candidates": [{
                    "content": {"role": "model", "parts": parts},
                    "finishReason": pending_finish or "STOP",
                    "index": 0,
                }]
            }
            if last_usage_meta:
                event_obj["usageMetadata"] = last_usage_meta
            emit_gemini_event(event_obj)
            final_emitted = True
            emitted_any_part = True
        while True:
            try:
                raw_line = response.readline()
            except (TimeoutError, socket.timeout) as read_err:
                stream_read_failed = f"timeout: {read_err}"
                break
            except (http.client.HTTPException, OSError) as read_err:
                stream_read_failed = f"{type(read_err).__name__}: {read_err}"
                break
            if not raw_line:
                break
            stripped = raw_line.strip()
            if not stripped:
                continue
            if not stripped.startswith(b"data:"):
                filtered_comments += 1
                continue
            data_payload = stripped[5:].strip()
            if not data_payload:
                continue
            if data_payload == b"[DONE]":
                upstream_completed = True
                emit_terminal_event()
                continue
            try:
                chunk_obj = json.loads(data_payload.decode("utf-8", "replace"))
            except Exception:
                continue
            if not isinstance(chunk_obj, dict):
                continue
            if isinstance(chunk_obj.get("usage"), dict):
                last_usage_meta = convert_openai_usage_to_gemini(chunk_obj["usage"])
            choices = chunk_obj.get("choices") or []
            if choices and isinstance(choices[0], dict):
                choice = choices[0]
                delta = choice.get("delta") or {}
                if not isinstance(delta, dict):
                    delta = {}
                out_parts = []
                reasoning_chunk = delta.get("reasoning_content") or delta.get("reasoning")
                if isinstance(reasoning_chunk, str) and reasoning_chunk:
                    out_parts.append({"text": reasoning_chunk, "thought": True})
                text_chunk = delta.get("content")
                if isinstance(text_chunk, str) and text_chunk:
                    out_parts.append({"text": text_chunk})
                for tc in delta.get("tool_calls") or []:
                    if not isinstance(tc, dict):
                        continue
                    tc_index = int(tc.get("index") or 0)
                    slot = tool_buffers.setdefault(tc_index, {"id": "", "name": "", "arguments": ""})
                    if tc.get("id"):
                        slot["id"] = str(tc["id"])
                    fn = tc.get("function") or {}
                    if fn.get("name"):
                        slot["name"] += str(fn["name"])
                    if fn.get("arguments"):
                        slot["arguments"] += str(fn["arguments"])
                if out_parts:
                    emitted_any_part = True
                    emit_gemini_event({
                        "candidates": [{
                            "content": {"role": "model", "parts": out_parts},
                            "index": 0,
                        }]
                    })
                if choice.get("finish_reason"):
                    pending_finish = map_openai_finish_reason(choice["finish_reason"])
                    upstream_completed = True
                    if tool_buffers:
                        tool_parts = build_pending_tool_parts()
                        if tool_parts:
                            emitted_any_part = True
                            emit_gemini_event({
                                "candidates": [{
                                    "content": {"role": "model", "parts": tool_parts},
                                    "index": 0,
                                }]
                            })
        if upstream_completed or pending_finish:
            if not final_emitted:
                emit_terminal_event()
        elif not final_emitted and strict_stream_termination_enabled(self.server):
            with STATS_LOCK:
                STATS["streams_truncated"] += 1
            emit_gemini_event({
                "error": {
                    "code": 502,
                    "status": "UNAVAILABLE",
                    "message": f"Upstream stream ended before completion: {stream_read_failed or 'connection closed'}",
                }
            })
            final_emitted = True
        self.wfile.write(b"0\r\n\r\n")
        self.wfile.flush()
        with STATS_LOCK:
            STATS["openai_translations"] += 1
            STATS["sse_comments_filtered"] += filtered_comments
        if last_usage_meta:
            record_usage(served_model, last_usage_meta)
    def do_GET(self):
        if self.path == "/health":
            self.send_json(200, {
                "status": "ok",
                "provider": self.server.provider_id,
                "upstream": self.server.upstream_base,
                "protocol": self.server.upstream_protocol,
                "port": self.server.server_port,
                "upstream_timeout": self.server.upstream_timeout,
                "max_output_tokens": getattr(self.server, "max_output_tokens", DEFAULT_MAX_OUTPUT_TOKENS),
                "failover_enabled": self.server.failover_enabled,
                "fallback_models": list(getattr(self.server, "fallback_models", []) or []),
                "cooldown_seconds": self.server.cooldown_seconds,
                "max_retry_wait": self.server.max_retry_wait,
                "retry_deadline_seconds": getattr(self.server, "retry_deadline_seconds", DEFAULT_RETRY_DEADLINE_SECONDS),
                "strict_stream_termination": self.server.strict_stream_termination,
                "min_interval_ms": self.server.min_interval_ms,
                "reasoning_effort": getattr(self.server, "reasoning_effort", ""),
                "active_cooldowns": get_active_cooldowns(),
                "uptime_seconds": round(time.time() - START_TIME, 2),
                "pid": os.getpid(),
                "aliases": {
                    "lite": resolve_alias_for_tier("lite", self.server),
                    "flash": resolve_alias_for_tier("flash", self.server),
                    "pro": resolve_alias_for_tier("pro", self.server),
                },
            })
            return
        if self.path == "/stats":
            with STATS_LOCK:
                snapshot = json.loads(json.dumps(STATS))
            snapshot["provider"] = self.server.provider_id
            snapshot["active_cooldowns"] = get_active_cooldowns()
            snapshot["uptime_seconds"] = round(time.time() - START_TIME, 2)
            self.send_json(200, snapshot)
            return
        if self.path.startswith("/v1beta/models"):
            models_list = []
            max_output_cap = getattr(self.server, "max_output_tokens", DEFAULT_MAX_OUTPUT_TOKENS)
            snapshot = load_catalog_snapshot(self.server)
            for item in snapshot.get("selected_models", []):
                model_id = str(item.get("id") or "").strip()
                if model_id:
                    item_max_output = int(item.get("max_output") or 0)
                    output_limit = min(item_max_output, max_output_cap) if item_max_output > 0 else max_output_cap
                    models_list.append({
                        "name": f"models/{model_id}",
                        "displayName": model_id,
                        "inputTokenLimit": int(item.get("context") or 256000),
                        "outputTokenLimit": output_limit,
                        "supportedGenerationMethods": ["generateContent", "streamGenerateContent"],
                    })
            self.send_json(200, {"models": models_list})
            return
        self.send_json(404, {"error": {"message": "Not found"}})
    def do_POST(self):
        try:
            raw_body = read_request_body(self)
        except ValueError as body_err:
            with STATS_LOCK:
                STATS["requests_total"] += 1
                STATS["requests_error"] += 1
            record_error("unknown", 400, f"Invalid request body: {body_err}", "", self.server.api_key)
            self.send_json(400, {"error": {"message": f"Invalid request body: {body_err}"}})
            return
        clean_path = normalize_path(self.path)
        if ":countTokens" in clean_path:
            self.send_json(200, {"totalTokens": max(1, len(raw_body) // 4)})
            return
        max_output_cap = getattr(self.server, "max_output_tokens", DEFAULT_MAX_OUTPUT_TOKENS)
        try:
            payload = normalize_gemini_payload(json.loads(raw_body.decode("utf-8")), max_output_cap=max_output_cap)
        except Exception as err:
            with STATS_LOCK:
                STATS["requests_total"] += 1
                STATS["requests_error"] += 1
            record_error("unknown", 400, f"Invalid JSON request: {err}", "", self.server.api_key)
            self.send_json(400, {"error": {"message": f"Invalid JSON: {err}"}})
            return
        clean_path, model_name, original_model = resolve_request_route(clean_path, self.server)
        with STATS_LOCK:
            STATS["requests_total"] += 1
            if original_model:
                route_key = f"{original_model} -> {model_name}"
                STATS["alias_routes"][route_key] = STATS["alias_routes"].get(route_key, 0) + 1
        incoming_key = self.headers.get("x-goog-api-key", "").strip()
        auth_header = self.headers.get("Authorization", "").strip()
        auth_token = auth_header[7:].strip() if auth_header.lower().startswith("bearer ") else ""
        if incoming_key and incoming_key != "proxy-managed":
            bearer_key = incoming_key
        elif auth_token and auth_token != "proxy-managed":
            bearer_key = auth_token
        else:
            bearer_key = self.server.api_key
        if not bearer_key:
            with STATS_LOCK:
                STATS["requests_error"] += 1
            record_error(model_name or "unknown", 401, "Missing API key", original_model, self.server.api_key)
            self.send_json(401, {"error": {"message": "API key is not configured"}})
            return
        is_stream = ":streamGenerateContent" in clean_path
        response, error_code, error_body, served_model, used_protocol = self.forward_with_resilience(clean_path, model_name, bearer_key, payload, is_stream, original_model=original_model)
        if response is None:
            with STATS_LOCK:
                STATS["requests_error"] += 1
            record_error(served_model or model_name or "unknown", error_code, error_body.decode("utf-8", "replace"), original_model, self.server.api_key)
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
            effective_model = served_model or model_name
            if used_protocol == "openai":
                if is_stream:
                    self.stream_openai_to_gemini_sse(response, effective_model)
                else:
                    body_bytes = response.read()
                    resp_obj = json.loads(body_bytes.decode("utf-8", "replace"))
                    gemini_obj = convert_openai_response_to_gemini(resp_obj)
                    encoded = json.dumps(gemini_obj, ensure_ascii=False).encode("utf-8")
                    with STATS_LOCK:
                        STATS["openai_translations"] += 1
                    if isinstance(gemini_obj, dict) and "usageMetadata" in gemini_obj:
                        record_usage(effective_model, gemini_obj["usageMetadata"])
                    self.send_response(response.status)
                    self.send_header("Content-Type", "application/json; charset=utf-8")
                    self.send_header("Content-Length", str(len(encoded)))
                    self.send_header("Connection", "close")
                    self.end_headers()
                    self.wfile.write(encoded)
            elif is_stream:
                content_type = response.headers.get("Content-Type", "text/event-stream")
                lowered_content_type = content_type.lower()
                is_sse_stream = ("text/event-stream" in lowered_content_type) or ("alt=sse" in clean_path.lower() and "application/json" not in lowered_content_type)
                self.send_response(response.status)
                self.send_header("Content-Type", content_type)
                self.send_header("Cache-Control", "no-cache")
                self.send_header("Transfer-Encoding", "chunked")
                self.send_header("Connection", "close")
                self.end_headers()
                last_usage = None
                pending_event_data = False
                filtered_comments = 0
                passthrough_completed = False
                while True:
                    try:
                        line = response.readline()
                    except (TimeoutError, socket.timeout, http.client.HTTPException, OSError):
                        break
                    if not line:
                        break
                    if is_sse_stream:
                        stripped = line.strip()
                        if not stripped:
                            if not pending_event_data:
                                continue
                            pending_event_data = False
                            passthrough_completed = True
                        elif stripped.startswith(b"data:"):
                            data_payload = stripped[5:].strip()
                            if not data_payload or data_payload == b"[DONE]":
                                filtered_comments += 1
                                continue
                            pending_event_data = True
                            try:
                                chunk_obj = json.loads(data_payload.decode("utf-8", "replace"))
                                if isinstance(chunk_obj, dict) and "usageMetadata" in chunk_obj:
                                    last_usage = chunk_obj["usageMetadata"]
                            except Exception:
                                pass
                        else:
                            filtered_comments += 1
                            continue
                        if not line.endswith(b"\n"):
                            line = line + b"\n"
                    self.write_chunk(line)
                if is_sse_stream and pending_event_data:
                    self.write_chunk(b"\r\n")
                    passthrough_completed = True
                if is_sse_stream and not passthrough_completed and strict_stream_termination_enabled(self.server):
                    with STATS_LOCK:
                        STATS["streams_truncated"] += 1
                    self.write_chunk(("data: " + json.dumps({
                        "error": {
                            "code": 502,
                            "status": "UNAVAILABLE",
                            "message": "Upstream stream ended before completion: connection closed",
                        }
                    }) + "\n\n").encode("utf-8"))
                self.wfile.write(b"0\r\n\r\n")
                self.wfile.flush()
                if filtered_comments:
                    with STATS_LOCK:
                        STATS["sse_comments_filtered"] += filtered_comments
                if last_usage:
                    record_usage(effective_model, last_usage)
            else:
                body_bytes = response.read()
                try:
                    resp_obj = json.loads(body_bytes.decode("utf-8", "replace"))
                    if isinstance(resp_obj, dict) and "usageMetadata" in resp_obj:
                        record_usage(effective_model, resp_obj["usageMetadata"])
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
    def send_single_attempt(self, upstream_url, model_name, bearer_key, request_payload, protocol, is_stream, clean_path=None, strip_depth=0):
        pace_model_request(model_name, self.server.min_interval_ms)
        encoded_body = json.dumps(request_payload, ensure_ascii=False).encode("utf-8")
        accept_header = "text/event-stream" if is_stream else "application/json"
        request_headers = {
            "Content-Type": "application/json",
            "Accept": accept_header,
            "Accept-Encoding": "identity",
            "User-Agent": "agy-proxy/2.0",
            "Connection": "keep-alive",
        }
        extra_headers = getattr(self.server, "extra_headers", None) or {}
        for h_name, h_val in extra_headers.items():
            request_headers[str(h_name)] = str(h_val)
        if protocol == "gemini" and getattr(self.server, "auth_header", "Authorization").lower() == "authorization" and "generativelanguage.googleapis.com" in self.server.upstream_base.lower():
            request_headers["x-goog-api-key"] = bearer_key
        else:
            auth_header_name = getattr(self.server, "auth_header", "Authorization") or "Authorization"
            auth_prefix = getattr(self.server, "auth_prefix", "Bearer ")
            request_headers[auth_header_name] = f"{auth_prefix}{bearer_key}"
        try:
            origin_key = self.server.upstream_base
            parsed_url = urllib.parse.urlsplit(upstream_url)
            request_path = parsed_url.path or "/"
            if parsed_url.query:
                request_path = f"{request_path}?{parsed_url.query}"
            raw_response = None
            connection = None
            for _ in range(2):
                connection, from_pool = acquire_upstream_connection(origin_key, self.server.upstream_timeout)
                try:
                    connection.request("POST", request_path, body=encoded_body, headers=request_headers)
                    raw_response = connection.getresponse()
                    break
                except (TimeoutError, socket.timeout):
                    try:
                        connection.close()
                    except Exception:
                        pass
                    raise
                except (http.client.RemoteDisconnected, http.client.BadStatusLine, ConnectionResetError, BrokenPipeError):
                    try:
                        connection.close()
                    except Exception:
                        pass
                    if not from_pool:
                        raise
                except Exception:
                    try:
                        connection.close()
                    except Exception:
                        pass
                    raise
            response = PooledUpstreamResponse(connection, raw_response, origin_key)
            if response.status < 400:
                return response, response.status, b"", False, 0.0
            retry_after = parse_retry_after_header(response.headers)
            error_body = response.read()
            response.close()
            if response.status == 400:
                err_text = error_body.decode("utf-8", "replace").lower()
                if protocol == "openai":
                    for optional_key in ("stream_options", "reasoning_effort", "response_format", "max_tokens", "temperature", "top_p"):
                        matches_err = (optional_key in err_text) or (optional_key == "reasoning_effort" and "reasoning" in err_text)
                        if matches_err and optional_key in request_payload and strip_depth < MAX_400_STRIP_DEPTH:
                            trimmed = dict(request_payload)
                            trimmed.pop(optional_key, None)
                            with STATS_LOCK:
                                STATS["requests_retried"] += 1
                            return self.send_single_attempt(upstream_url, model_name, bearer_key, trimmed, protocol, is_stream, clean_path, strip_depth + 1)
                elif any(token in err_text for token in ("thinking", "thinkingconfig", "thinkingbudget", "thought_signature", "thoughtsignature")):
                    stripped_payload = sanitize_cross_model_payload(request_payload)
                    gen_cfg = stripped_payload.get("generationConfig")
                    removed_thinking = isinstance(gen_cfg, dict) and "thinkingConfig" in gen_cfg
                    if removed_thinking:
                        gen_cfg.pop("thinkingConfig", None)
                    if (removed_thinking or stripped_payload != request_payload) and strip_depth < MAX_400_STRIP_DEPTH:
                        with STATS_LOCK:
                            STATS["requests_retried"] += 1
                        return self.send_single_attempt(upstream_url, model_name, bearer_key, stripped_payload, protocol, is_stream, clean_path, strip_depth + 1)
            return None, response.status, error_body, response.status in RETRYABLE_STATUS_CODES, retry_after
        except (TimeoutError, socket.timeout) as err:
            msg = json.dumps({"error": {"message": f"Upstream timeout after {self.server.upstream_timeout}s: {err}"}}).encode("utf-8")
            return None, 504, msg, False, 0.0
        except urllib.error.URLError as err:
            is_timeout = isinstance(err.reason, (TimeoutError, socket.timeout))
            msg = json.dumps({"error": {"message": f"Upstream connection error: {err}"}}).encode("utf-8")
            return None, 502, msg, not is_timeout, 0.0
        except Exception as err:
            msg = json.dumps({"error": {"message": f"Upstream connection error: {err}"}}).encode("utf-8")
            return None, 502, msg, True, 0.0
    def attempt_candidate(self, clean_path, candidate, primary_model, primary_family, bearer_key, gemini_payload, is_stream):
        protocol = resolve_upstream_protocol(candidate, self.server)
        if protocol == "openai":
            chat_path = getattr(self.server, "chat_path", "/v1/chat/completions") or "/v1/chat/completions"
            upstream_url = f"{self.server.upstream_base}{chat_path}"
            max_output_cap = getattr(self.server, "max_output_tokens", DEFAULT_MAX_OUTPUT_TOKENS)
            reasoning_effort = getattr(self.server, "reasoning_effort", "")
            request_payload = gemini_to_openai_request(
                gemini_payload,
                candidate,
                is_stream,
                max_output_cap=max_output_cap,
                reasoning_effort=reasoning_effort,
            )
        else:
            candidate_path = replace_model_in_path(clean_path, candidate) if candidate != primary_model else clean_path
            upstream_url = self.server.upstream_base + candidate_path
            request_payload = sanitize_cross_model_payload(gemini_payload) if (candidate != primary_model and infer_family_from_id(candidate) != primary_family) else gemini_payload
        response, status_code, error_body, retryable, retry_after = self.send_single_attempt(
            upstream_url, candidate, bearer_key, request_payload, protocol, is_stream, clean_path
        )
        return response, status_code, error_body, retryable, retry_after, protocol
    def forward_with_resilience(self, clean_path, primary_model, bearer_key, payload, is_stream, original_model=""):
        candidates = build_failover_candidates(primary_model, self.server, original_model)
        if not candidates:
            upstream_url = self.server.upstream_base + clean_path
            response, status_code, error_body, _, _ = self.send_single_attempt(
                upstream_url, "", bearer_key, payload, "gemini", is_stream, clean_path
            )
            return response, status_code, error_body, primary_model, "gemini"
        ready_candidates = [candidate for candidate in candidates if get_cooldown_remaining(candidate) <= 0.0]
        last_status = 502
        last_body = b""
        last_model = primary_model
        last_protocol = resolve_upstream_protocol(primary_model, self.server)
        last_retryable = False
        saw_retryable = False
        last_retry_after = 0.0
        primary_was_cooling = primary_model not in ready_candidates
        primary_family = infer_family_from_id(primary_model)
        for candidate in ready_candidates:
            response, status_code, error_body, retryable, retry_after, protocol = self.attempt_candidate(
                clean_path, candidate, primary_model, primary_family, bearer_key, payload, is_stream
            )
            if response is not None:
                clear_model_cooldown(candidate)
                if candidate != primary_model:
                    reason = "primary_cooldown" if primary_was_cooling else f"http_{last_status}"
                    record_failover_event(primary_model, candidate, reason, self.server.api_key)
                return response, status_code, b"", candidate, protocol
            last_status = status_code
            last_body = error_body
            last_model = candidate
            last_protocol = protocol
            last_retryable = retryable
            if retryable:
                saw_retryable = True
            last_retry_after = retry_after
            if not retryable:
                if candidate == primary_model:
                    return None, status_code, error_body, candidate, protocol
                continue
            if status_code == 429:
                cooldown_duration = retry_after if retry_after > 0.0 else float(self.server.cooldown_seconds)
                set_model_cooldown(candidate, min(max(1.0, cooldown_duration), 120.0))
                if len(ready_candidates) > 1:
                    continue
                break
            if len(ready_candidates) > 1:
                time.sleep(TRANSIENT_BACKOFF_SECONDS[0])
                with STATS_LOCK:
                    STATS["requests_retried"] += 1
                response, status_code, error_body, retryable, retry_after, protocol = self.attempt_candidate(
                    clean_path, candidate, primary_model, primary_family, bearer_key, payload, is_stream
                )
                if response is not None:
                    clear_model_cooldown(candidate)
                    if candidate != primary_model:
                        reason = "primary_cooldown" if primary_was_cooling else f"http_{last_status}"
                        record_failover_event(primary_model, candidate, reason, self.server.api_key)
                    return response, status_code, b"", candidate, protocol
                last_status = status_code
                last_body = error_body
                last_model = candidate
                last_protocol = protocol
                last_retryable = retryable
                if retryable:
                    saw_retryable = True
                last_retry_after = retry_after
                if status_code == 429:
                    cooldown_duration = retry_after if retry_after > 0.0 else float(self.server.cooldown_seconds)
                    set_model_cooldown(candidate, min(max(1.0, cooldown_duration), 120.0))
                elif retryable:
                    set_model_cooldown(candidate, min(20.0, float(self.server.cooldown_seconds)))
                continue
            break
        if not saw_retryable and ready_candidates:
            return None, last_status, last_body, last_model, last_protocol
        wait_budget = min(float(self.server.max_retry_wait), float(self.server.retry_deadline_seconds))
        waited_total = 0.0
        backoff_schedule = RATE_LIMIT_BACKOFF_SECONDS if (last_status == 429 or not ready_candidates) else TRANSIENT_BACKOFF_SECONDS
        for base_delay in backoff_schedule:
            remaining_budget = wait_budget - waited_total
            if remaining_budget <= 0.5:
                break
            target_model = min(candidates, key=lambda item: get_cooldown_remaining(item))
            cooldown_left = get_cooldown_remaining(target_model)
            if last_retry_after > 0.0:
                desired_delay = last_retry_after
            elif cooldown_left > 0.0 and cooldown_left <= remaining_budget:
                desired_delay = cooldown_left
            else:
                desired_delay = base_delay
            jitter = random.uniform(0.15, 0.65)
            sleep_seconds = min(remaining_budget, max(0.5, desired_delay + jitter))
            if sleep_seconds >= remaining_budget and desired_delay + jitter > remaining_budget:
                with STATS_LOCK:
                    STATS["retry_deadline_exceeded"] += 1
                break
            time.sleep(sleep_seconds)
            waited_total += sleep_seconds
            with STATS_LOCK:
                STATS["requests_retried"] += 1
                if last_status == 429 or not ready_candidates:
                    STATS["rate_limit_waits"] += 1
            response, status_code, error_body, retryable, retry_after, protocol = self.attempt_candidate(
                clean_path, target_model, primary_model, primary_family, bearer_key, payload, is_stream
            )
            if response is not None:
                clear_model_cooldown(target_model)
                if target_model != primary_model:
                    record_failover_event(primary_model, target_model, "post_wait_failover", self.server.api_key)
                return response, status_code, b"", target_model, protocol
            last_status = status_code
            last_body = error_body
            last_model = target_model
            last_protocol = protocol
            last_retryable = retryable
            last_retry_after = retry_after
            if not retryable:
                break
            if status_code == 429:
                cooldown_duration = retry_after if retry_after > 0.0 else float(self.server.cooldown_seconds)
                set_model_cooldown(target_model, min(max(1.0, cooldown_duration), 120.0))
        return None, last_status, last_body, last_model, last_protocol
def main():
    parser = argparse.ArgumentParser(description="Antigravity multi-provider normalization proxy")
    parser.add_argument("--provider", default=os.environ.get("AGY_PROXY_PROVIDER", "vilao"))
    parser.add_argument("--env-file", default="")
    parser.add_argument("--cache-file", default="")
    parser.add_argument("--host", default="")
    parser.add_argument("--port", default="")
    parser.add_argument("--upstream", default="")
    parser.add_argument("--protocol", default="")
    args = parser.parse_args()
    overrides = {
        "host": args.host,
        "port": args.port,
        "upstream": args.upstream,
        "protocol": args.protocol,
    }
    config = resolve_config(args.provider, env_file=args.env_file, cache_file=args.cache_file, cli_overrides=overrides)
    if config["host"] not in ("127.0.0.1", "localhost"):
        print("ERROR: Proxy must bind to loopback only.", file=sys.stderr)
        return 1
    server = ProxyHTTPServer((config["host"], config["port"]), ProxyRequestHandler)
    server.provider_id = config["provider_id"]
    server.api_key = config["api_key"]
    server.upstream_base = config["upstream_base"]
    server.upstream_protocol = config["upstream_protocol"]
    server.chat_path = config["chat_path"]
    server.auth_header = config["auth_header"]
    server.auth_prefix = config["auth_prefix"]
    server.extra_headers = config["extra_headers"]
    server.cache_path = config["cache_path"]
    server.max_output_tokens = config["max_output_tokens"]
    server.upstream_timeout = config["upstream_timeout"]
    server.failover_enabled = config["failover_enabled"]
    server.fallback_models = config["fallback_models"]
    server.cooldown_seconds = config["cooldown_seconds"]
    server.max_retry_wait = config["max_retry_wait"]
    server.retry_deadline_seconds = config["retry_deadline_seconds"]
    server.strict_stream_termination = config["strict_stream_termination"]
    server.min_interval_ms = config["min_interval_ms"]
    server.reasoning_effort = config["reasoning_effort"]
    server.tier_lite_model = config["tier_lite_model"]
    server.tier_flash_model = config["tier_flash_model"]
    server.tier_pro_model = config["tier_pro_model"]
    def handle_signal(signum, frame):
        threading.Thread(target=server.shutdown, daemon=True).start()
    signal.signal(signal.SIGTERM, handle_signal)
    signal.signal(signal.SIGINT, handle_signal)
    print(f"agy-proxy ({config['provider_id']}) listening on http://{config['host']}:{config['port']} -> {config['upstream_base']} ({config['upstream_protocol']})", flush=True)
    try:
        server.serve_forever()
    finally:
        server.server_close()
        discard_upstream_pool()
    return 0
if __name__ == "__main__":
    sys.exit(main())
