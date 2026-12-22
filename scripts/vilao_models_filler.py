#!/usr/bin/env python3
import argparse
import datetime
import json
import os
import sys
import time
import urllib.error
import urllib.request
HOME_DIR = os.path.expanduser("~")
DEFAULT_ENV_PATH = os.path.join(HOME_DIR, ".config", "agy-vilao-proxy", "env")
DEFAULT_OUTPUT_SETTINGS = os.path.join(HOME_DIR, ".config", "agy-vilao-proxy", "settings.json")
DEFAULT_CACHE_PATH = os.path.join(HOME_DIR, ".config", "agy-vilao-proxy", "models_cache.json")
DEFAULT_BASE_SETTINGS = os.path.join(HOME_DIR, ".gemini", "antigravity-cli", "settings.json")
DEFAULT_UPSTREAM_BASE = "https://api.vilao.ai"
DEFAULT_MAX_CONTEXT = 256000
MIN_MAX_CONTEXT = 64000
MAX_MAX_CONTEXT = 1000000
SCHEMA_VERSION = 8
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
def normalize_upstream_root(raw_url):
    cleaned = str(raw_url or "").strip().rstrip("/")
    if cleaned.endswith("/v1"):
        cleaned = cleaned[:-3].rstrip("/")
    return cleaned or DEFAULT_UPSTREAM_BASE
def resolve_setting(setting_name, file_values, default_value=""):
    env_value = os.environ.get(setting_name, "").strip()
    if env_value:
        return env_value
    file_value = file_values.get(setting_name, "").strip()
    if file_value:
        return file_value
    return default_value
def resolve_api_key(env_path):
    file_values = load_env_file(env_path)
    return resolve_setting("VILAO_API_KEY", file_values)
def resolve_upstream_base(cli_value, env_path):
    raw = str(cli_value or "").strip()
    if not raw:
        file_values = load_env_file(env_path)
        raw = resolve_setting("VILAO_UPSTREAM_BASE", file_values)
    return normalize_upstream_root(raw)
def resolve_max_context(cli_value, env_path):
    if cli_value and cli_value > 0:
        return min(max(int(cli_value), MIN_MAX_CONTEXT), MAX_MAX_CONTEXT)
    file_values = load_env_file(env_path)
    raw = resolve_setting("AGY_VILAO_MAX_CONTEXT", file_values)
    if raw:
        try:
            return min(max(int(raw), MIN_MAX_CONTEXT), MAX_MAX_CONTEXT)
        except ValueError:
            pass
    return DEFAULT_MAX_CONTEXT
def http_get_json(url, headers=None, timeout_seconds=20):
    request_headers = {"User-Agent": "agy-vilao-models-filler/1.0"}
    if headers:
        request_headers.update(headers)
    request = urllib.request.Request(url, headers=request_headers, method="GET")
    with urllib.request.urlopen(request, timeout=timeout_seconds) as response:
        payload = response.read().decode("utf-8", "replace")
    return json.loads(payload)
def infer_family(model_id):
    lowered = str(model_id or "").lower()
    if "hy4" in lowered or "hunyuan" in lowered:
        return "hunyuan"
    for family in ("claude", "deepseek", "gemini", "gpt", "o1", "o3", "o4", "qwen", "glm", "kimi", "grok"):
        if family in lowered:
            return family
    return "other"
def parse_exclude_models(raw_value):
    text = str(raw_value or "").strip()
    if not text:
        return []
    if text.startswith("["):
        try:
            parsed = json.loads(text)
            if isinstance(parsed, list):
                return sorted({str(item).strip() for item in parsed if str(item).strip()})
        except ValueError:
            pass
    return sorted({token.strip() for token in text.split(",") if token.strip()})
def parse_extra_models(raw_value):
    if not raw_value:
        return []
    try:
        parsed = json.loads(raw_value)
    except ValueError as err:
        print(f"WARNING: AGY_VILAO_EXTRA_MODELS is not valid JSON ({err}); ignoring it.", file=sys.stderr)
        return []
    raw_items = parsed.get("models") if isinstance(parsed, dict) else parsed
    if not isinstance(raw_items, list):
        print("WARNING: AGY_VILAO_EXTRA_MODELS must be a list of model objects; ignoring it.", file=sys.stderr)
        return []
    extra_models = []
    for raw_item in raw_items:
        if isinstance(raw_item, str):
            raw_item = {"id": raw_item}
        if not isinstance(raw_item, dict):
            continue
        model_id = str(raw_item.get("id") or "").strip()
        if not model_id:
            continue
        item = dict(raw_item)
        item["id"] = model_id
        item["source"] = "extra"
        extra_models.append(item)
    return extra_models
def build_custom_model_entry(item, max_context_cap):
    model_id = item["id"]
    raw_context = int(item.get("context") or 0)
    base_context = raw_context if raw_context >= MIN_MAX_CONTEXT else max_context_cap
    max_tokens = min(base_context, max_context_cap)
    model_options = item.get("model_options") if isinstance(item.get("model_options"), dict) else {}
    supports_images = model_options["supports_vision"] if isinstance(model_options.get("supports_vision"), bool) else True
    supports_tools = model_options["supports_tools"] if isinstance(model_options.get("supports_tools"), bool) else True
    return model_id, {
        "modelName": f"gemini-api://{model_id}",
        "label": model_id,
        "maxTokens": max_tokens,
        "toolFormatterType": "TOOL_FORMATTER_TYPE_NONE",
        "modelFeatures": {
            "supportsImages": supports_images,
            "supportsVideo": False,
            "supportsPdf": True,
            "supportsAudio": False,
            "supportsToolCalls": supports_tools,
            "supportsThinking": True,
            "zeroShotCapable": True,
        },
    }
def build_settings_payload(selected_models, base_settings_path, output_settings_path, max_context_cap):
    base = {}
    if os.path.isfile(base_settings_path):
        try:
            with open(base_settings_path, "r", encoding="utf-8") as handle:
                base = json.load(handle)
        except Exception:
            base = {}
    existing_model = ""
    if os.path.isfile(output_settings_path):
        try:
            with open(output_settings_path, "r", encoding="utf-8") as handle:
                existing_model = str(json.load(handle).get("model") or "")
        except Exception:
            existing_model = ""
    custom_models = {}
    first_model_label = ""
    first_text_label = ""
    for item in selected_models:
        key_slug, model_entry = build_custom_model_entry(item, max_context_cap)
        custom_models[key_slug] = model_entry
        if not first_model_label:
            first_model_label = model_entry["label"]
        if not first_text_label and item.get("active", True) and item.get("model_type", "text") in ("", "text"):
            first_text_label = model_entry["label"]
    default_label = existing_model if existing_model in custom_models else (first_text_label or first_model_label)
    merged = {
        "modelProvider": "gemini",
        "model": default_label,
        "agentMode": "accept-edits",
        "toolPermission": "always-proceed",
        "allowNonWorkspaceAccess": True,
        "artifactReviewPolicy": "always-proceed",
        "usageIndicators": ["context"],
        "customModelsConfig": {
            "customModels": custom_models,
        },
    }
    for preserved_key in ("trustedWorkspaces", "colorScheme", "lightColorScheme", "darkColorScheme"):
        if preserved_key in base:
            merged[preserved_key] = base[preserved_key]
    return merged
def write_text_atomic(path, content):
    parent = os.path.dirname(path)
    if parent:
        os.makedirs(parent, exist_ok=True)
    tmp_path = f"{path}.tmp.{os.getpid()}"
    with open(tmp_path, "w", encoding="utf-8") as handle:
        handle.write(content)
    os.replace(tmp_path, path)
def write_json_atomic(path, payload):
    write_text_atomic(path, json.dumps(payload, indent=2, ensure_ascii=False) + "\n")
def compute_extra_models_signature(extra_models):
    return json.dumps(extra_models or [], sort_keys=True, ensure_ascii=False, separators=(",", ":"))
def count_configured_models(settings_path):
    try:
        with open(settings_path, "r", encoding="utf-8") as handle:
            data = json.load(handle)
    except Exception:
        return 0
    custom = (data.get("customModelsConfig") or {}).get("customModels") or {}
    return len(custom) if isinstance(custom, dict) else 0
def is_cache_fresh(cache_path, output_settings_path, max_age_seconds, now_ts, expected_max_context, expected_upstream, expected_extra_model_ids=None, expected_extra_signature=None, expected_exclude_models=None):
    if max_age_seconds <= 0 or not os.path.isfile(cache_path) or not os.path.isfile(output_settings_path):
        return False
    try:
        with open(cache_path, "r", encoding="utf-8") as handle:
            cache = json.load(handle)
        if int(cache.get("schema_version") or 0) != SCHEMA_VERSION:
            return False
        if int(cache.get("max_context_cap") or 0) != int(expected_max_context):
            return False
        if normalize_upstream_root(cache.get("upstream_base", "")) != expected_upstream:
            return False
        if expected_extra_model_ids is not None and list(cache.get("extra_model_ids") or []) != list(expected_extra_model_ids):
            return False
        if expected_extra_signature is not None and cache.get("extra_models_signature") != expected_extra_signature:
            return False
        if expected_exclude_models is not None and list(cache.get("exclude_models") or []) != list(expected_exclude_models):
            return False
        generated_at = float(cache.get("generated_at", 0))
        if now_ts - generated_at > max_age_seconds:
            return False
        return isinstance(cache.get("selected_models"), list)
    except Exception:
        return False
def format_model_type_label(item):
    endpoints = item.get("supported_endpoint_types") or []
    if endpoints:
        return ",".join(endpoints)
    return item.get("model_type") or "openai"
def format_provider_label(item):
    return item.get("provider_prefix") or item.get("owned_by") or "-"
def render_models_table(selected_models, upstream_base):
    lines = [
        f"Provider /v1/models Snapshot ({upstream_base})",
        f"Total models loaded into /model (unfiltered): {len(selected_models)}",
        "# | Model | Type | Provider | Pricing | Context",
        "--- | --- | --- | --- | --- | ---",
    ]
    for rank, item in enumerate(selected_models, 1):
        type_label = format_model_type_label(item)
        provider_label = format_provider_label(item)
        pricing_mode = item.get("pricing_mode") or "-"
        ctx = str(item.get("context") or "default")
        lines.append(f"{rank} | {item['id']} | {type_label} | {provider_label} | {pricing_mode} | {ctx}")
    return "\n".join(lines)
def write_survey_report(report_path, cache_data, now_ts):
    utc_str = datetime.datetime.fromtimestamp(now_ts, tz=datetime.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    upstream_base = cache_data.get("upstream_base", DEFAULT_UPSTREAM_BASE)
    selected_models = cache_data.get("selected_models", [])
    lines = [
        "# Bao cao Danh sach Model Live (agy-vilao)",
        "",
        f"Cap nhat luc: `{utc_str}` | Upstream: `{upstream_base}` | Tong model tren `/v1/models`: `{len(selected_models)}`",
        "",
        "| Hang | Model | Type | Provider | Pricing | Context |",
        "| :--- | :--- | :--- | :--- | :--- | :--- |",
    ]
    for rank, item in enumerate(selected_models, 1):
        type_label = format_model_type_label(item)
        provider_label = format_provider_label(item)
        pricing_mode = item.get("pricing_mode") or "-"
        ctx = str(item.get("context") or "default")
        lines.append(f"| {rank} | `{item['id']}` | `{type_label}` | `{provider_label}` | `{pricing_mode}` | {ctx} |")
    write_text_atomic(report_path, "\n".join(lines) + "\n")
def main():
    parser = argparse.ArgumentParser(description="Sync /v1/models from Vilao AI into agy-vilao settings.json")
    parser.add_argument("--env-file", default=DEFAULT_ENV_PATH)
    parser.add_argument("--output-settings", default=DEFAULT_OUTPUT_SETTINGS)
    parser.add_argument("--cache-file", default=DEFAULT_CACHE_PATH)
    parser.add_argument("--base-settings", default=DEFAULT_BASE_SETTINGS)
    parser.add_argument("--upstream", default="")
    parser.add_argument("--max-context", type=int, default=0)
    parser.add_argument("--refresh-if-stale", type=int, default=0)
    parser.add_argument("--fast-sync", action="store_true")
    parser.add_argument("--print-table", action="store_true")
    parser.add_argument("--write-report", default="")
    parser.add_argument("--allow-empty", action="store_true")
    args = parser.parse_args()
    now_ts = time.time()
    max_context_cap = resolve_max_context(args.max_context, args.env_file)
    upstream_base = resolve_upstream_base(args.upstream, args.env_file)
    env_values = load_env_file(args.env_file)
    configured_extra_models = parse_extra_models(resolve_setting("AGY_VILAO_EXTRA_MODELS", env_values))
    exclude_models = parse_exclude_models(resolve_setting("AGY_VILAO_EXCLUDE_MODELS", env_values))
    exclude_set = set(exclude_models)
    extra_model_ids = [item["id"] for item in configured_extra_models if item["id"] not in exclude_set]
    extra_signature = compute_extra_models_signature([item for item in configured_extra_models if item["id"] not in exclude_set])
    if args.refresh_if_stale > 0 and is_cache_fresh(args.cache_file, args.output_settings, args.refresh_if_stale, now_ts, max_context_cap, upstream_base, extra_model_ids, extra_signature, exclude_models):
        if args.print_table or args.write_report:
            with open(args.cache_file, "r", encoding="utf-8") as handle:
                cached = json.load(handle)
            if args.print_table:
                print(render_models_table(cached.get("selected_models", []), upstream_base))
            if args.write_report:
                write_survey_report(args.write_report, cached, now_ts)
        return 0
    api_key = resolve_api_key(args.env_file)
    if not api_key:
        print(f"ERROR: VILAO_API_KEY is missing. Set it in env or {args.env_file}.", file=sys.stderr)
        return 1
    models_url = f"{upstream_base}/v1/models"
    try:
        v1_payload = http_get_json(models_url, {"Authorization": f"Bearer {api_key}"}, 15)
    except urllib.error.HTTPError as err:
        print(f"ERROR: {models_url} returned HTTP {err.code}", file=sys.stderr)
        return 1
    except Exception as err:
        print(f"ERROR: Failed to fetch {models_url}: {err}", file=sys.stderr)
        return 1
    raw_models = v1_payload.get("data", []) or []
    selected_models = []
    seen_ids = set()
    for raw in raw_models:
        if not isinstance(raw, dict):
            continue
        model_id = str(raw.get("id") or "").strip()
        if not model_id or model_id in seen_ids or model_id in exclude_set:
            continue
        seen_ids.add(model_id)
        endpoint_types = raw.get("supported_endpoint_types")
        if not isinstance(endpoint_types, list):
            endpoint_types = []
        raw_options = raw.get("model_options")
        model_options = raw_options if isinstance(raw_options, dict) else {}
        selected_models.append({
            "id": model_id,
            "model_id": str(raw.get("model_id") or "").strip(),
            "provider_prefix": str(raw.get("provider_prefix") or "").strip(),
            "model_type": str(raw.get("model_type") or "").strip().lower(),
            "pricing_mode": str(raw.get("pricing_mode") or "").strip().lower(),
            "active": bool(raw["active"]) if isinstance(raw.get("active"), bool) else True,
            "model_options": model_options,
            "context": int(raw.get("context") or raw.get("context_length") or 0),
            "max_output": int(raw.get("max_output") or 0),
            "owned_by": str(raw.get("owned_by") or "").strip(),
            "supported_endpoint_types": [str(item).strip().lower() for item in endpoint_types if str(item).strip()],
            "pricing": raw.get("pricing") or {},
            "family": infer_family(model_id),
        })
    for extra_item in configured_extra_models:
        if extra_item["id"] in seen_ids or extra_item["id"] in exclude_set:
            continue
        seen_ids.add(extra_item["id"])
        extra_model_options = extra_item.get("model_options")
        selected_models.append({
            "id": extra_item["id"],
            "model_id": str(extra_item.get("model_id") or extra_item["id"].split("/")[-1]).strip(),
            "provider_prefix": str(extra_item.get("provider_prefix") or extra_item["id"].split("/")[0]).strip(),
            "model_type": str(extra_item.get("model_type") or "text").strip().lower(),
            "pricing_mode": str(extra_item.get("pricing_mode") or "").strip().lower(),
            "active": extra_item.get("active") is not False,
            "model_options": extra_model_options if isinstance(extra_model_options, dict) else {},
            "context": int(extra_item.get("context") or 0),
            "max_output": int(extra_item.get("max_output") or 0),
            "owned_by": str(extra_item.get("owned_by") or "").strip(),
            "supported_endpoint_types": [],
            "pricing": extra_item.get("pricing") or {},
            "family": infer_family(extra_item["id"]),
            "source": "extra",
        })
    if not selected_models and not args.allow_empty:
        existing_count = count_configured_models(args.output_settings)
        if existing_count > 0:
            print(
                f"ERROR: {models_url} returned 0 models while {existing_count} models are already configured. "
                f"Keeping {args.output_settings} and {args.cache_file} unchanged so the model list survives a bad "
                "response. Check token permissions/group on the provider, then re-run sync. "
                "Pass --allow-empty to overwrite anyway.",
                file=sys.stderr,
            )
            return 2
    settings_payload = build_settings_payload(selected_models, args.base_settings, args.output_settings, max_context_cap)
    write_json_atomic(args.output_settings, settings_payload)
    cache_payload = {
        "schema_version": SCHEMA_VERSION,
        "generated_at": now_ts,
        "max_context_cap": max_context_cap,
        "upstream_base": upstream_base,
        "extra_model_ids": extra_model_ids,
        "extra_models_signature": extra_signature,
        "exclude_models": exclude_models,
        "total_v1_models": len(selected_models),
        "selected_models": selected_models,
    }
    write_json_atomic(args.cache_file, cache_payload)
    if args.print_table:
        print(render_models_table(selected_models, upstream_base))
    if args.write_report:
        write_survey_report(args.write_report, cache_payload, now_ts)
    if not selected_models:
        print(f"WARNING: {models_url} returned 0 models; subscribe at least one model to this API key in Vilao Console.", file=sys.stderr)
    return 0
if __name__ == "__main__":
    sys.exit(main())
