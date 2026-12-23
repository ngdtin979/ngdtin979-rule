#!/usr/bin/env python3
import argparse
import datetime
import fnmatch
import json
import os
import sys
import time
import urllib.error
import urllib.request
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)
import agy_providers
DEFAULT_UPSTREAM_BASE = "https://api.vilao.ai"
DEFAULT_MAX_CONTEXT = 256000
MIN_MAX_CONTEXT = 64000
MAX_MAX_CONTEXT = 1000000
DEFAULT_MAX_OUTPUT_TOKENS = 65536
MIN_MAX_OUTPUT_TOKENS = 1024
MAX_MAX_OUTPUT_TOKENS = 131072
DEFAULT_SYNC_TIMEOUT_SECONDS = 10
SCHEMA_VERSION = 10
def normalize_upstream_root(raw_url):
    return agy_providers.normalize_upstream_root(raw_url, DEFAULT_UPSTREAM_BASE)
def resolve_bounded_int(cli_value, env_raw, default_value, min_value, max_value):
    if cli_value and cli_value > 0:
        return min(max(int(cli_value), min_value), max_value)
    text = str(env_raw or "").strip()
    if text:
        try:
            return min(max(int(text), min_value), max_value)
        except ValueError:
            pass
    return default_value
def resolve_max_context(cli_value, resolved_env):
    return resolve_bounded_int(cli_value, resolved_env.get("max_context"), DEFAULT_MAX_CONTEXT, MIN_MAX_CONTEXT, MAX_MAX_CONTEXT)
def resolve_max_output_tokens(resolved_env):
    return resolve_bounded_int(0, resolved_env.get("max_output_tokens"), DEFAULT_MAX_OUTPUT_TOKENS, MIN_MAX_OUTPUT_TOKENS, MAX_MAX_OUTPUT_TOKENS)
def resolve_sync_timeout(resolved_env):
    return resolve_bounded_int(0, resolved_env.get("sync_timeout_seconds"), DEFAULT_SYNC_TIMEOUT_SECONDS, 3, 120)
def http_get_json(url, headers=None, timeout_seconds=20):
    request_headers = {"User-Agent": "agy-models-filler/2.0"}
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
    return sorted(set(agy_providers.parse_config_list(raw_value)))
def matches_model_patterns(model_id, patterns):
    for pattern in patterns or ():
        if not pattern:
            continue
        if any(ch in pattern for ch in ("*", "?", "[")):
            if fnmatch.fnmatchcase(model_id, pattern):
                return True
        elif model_id == pattern:
            return True
    return False
def parse_extra_models(raw_value):
    if not raw_value:
        return []
    if isinstance(raw_value, list):
        raw_items = raw_value
    else:
        try:
            parsed = json.loads(raw_value)
        except ValueError as err:
            print(f"WARNING: EXTRA_MODELS is not valid JSON ({err}); ignoring it.", file=sys.stderr)
            return []
        raw_items = parsed.get("models") if isinstance(parsed, dict) else parsed
    if not isinstance(raw_items, list):
        print("WARNING: EXTRA_MODELS must be a list of model objects; ignoring it.", file=sys.stderr)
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
    supports_thinking = model_options["supports_thinking"] if isinstance(model_options.get("supports_thinking"), bool) else True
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
            "supportsThinking": supports_thinking,
            "zeroShotCapable": True,
        },
    }
def build_settings_payload(selected_models, base_settings_path, output_settings_path, max_context_cap, preferred_default_model=""):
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
    preferred = str(preferred_default_model or "").strip()
    if preferred and preferred in custom_models:
        default_label = preferred
    elif existing_model in custom_models:
        default_label = existing_model
    else:
        default_label = first_text_label or first_model_label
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
def is_cache_fresh(
    cache_path,
    output_settings_path,
    max_age_seconds,
    now_ts,
    expected_max_context,
    expected_upstream,
    expected_extra_model_ids=None,
    expected_extra_signature=None,
    expected_exclude_models=None,
    expected_provider_id=None,
    expected_include_models=None,
    expected_max_output=None,
    expected_default_model=None,
):
    if max_age_seconds <= 0 or not os.path.isfile(cache_path) or not os.path.isfile(output_settings_path):
        return False
    try:
        with open(cache_path, "r", encoding="utf-8") as handle:
            cache = json.load(handle)
        if int(cache.get("schema_version") or 0) != SCHEMA_VERSION:
            return False
        if expected_provider_id and str(cache.get("provider_id") or "") != str(expected_provider_id):
            return False
        if int(cache.get("max_context_cap") or 0) != int(expected_max_context):
            return False
        if expected_max_output is not None and int(cache.get("max_output_cap") or 0) != int(expected_max_output):
            return False
        if expected_default_model is not None and str(cache.get("default_model") or "") != str(expected_default_model):
            return False
        if normalize_upstream_root(cache.get("upstream_base", "")) != expected_upstream:
            return False
        if expected_extra_model_ids is not None and list(cache.get("extra_model_ids") or []) != list(expected_extra_model_ids):
            return False
        if expected_extra_signature is not None and cache.get("extra_models_signature") != expected_extra_signature:
            return False
        if expected_include_models is not None and list(cache.get("include_models") or []) != list(expected_include_models):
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
def render_models_table(selected_models, upstream_base, provider_id=""):
    header = f"Provider /v1/models Snapshot ({provider_id}: {upstream_base})" if provider_id else f"Provider /v1/models Snapshot ({upstream_base})"
    lines = [
        header,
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
    provider_id = cache_data.get("provider_id", "provider")
    selected_models = cache_data.get("selected_models", [])
    lines = [
        f"# Danh sach Model Live ({provider_id})",
        "",
        f"Cap nhat luc: `{utc_str}` | Upstream: `{upstream_base}` | Tong model: `{len(selected_models)}`",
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
    agy_providers.write_text_atomic(report_path, "\n".join(lines) + "\n")
def normalize_catalog_entries(raw_models, static_and_extra_models, exclude_patterns, include_patterns=None):
    selected_models = []
    seen_ids = set()
    include_list = list(include_patterns or [])
    exclude_list = list(exclude_patterns or [])
    for raw in raw_models:
        if not isinstance(raw, dict):
            continue
        model_id = str(raw.get("id") or raw.get("name") or "").strip()
        if model_id.startswith("models/"):
            model_id = model_id[7:]
        if not model_id or model_id in seen_ids:
            continue
        if include_list and not matches_model_patterns(model_id, include_list):
            continue
        if matches_model_patterns(model_id, exclude_list):
            continue
        seen_ids.add(model_id)
        endpoint_types = raw.get("supported_endpoint_types")
        if not isinstance(endpoint_types, list):
            endpoint_types = []
        top_provider = raw.get("top_provider") if isinstance(raw.get("top_provider"), dict) else {}
        architecture = raw.get("architecture") if isinstance(raw.get("architecture"), dict) else {}
        raw_params = raw.get("supported_parameters")
        supported_params = {str(p).strip().lower() for p in raw_params} if isinstance(raw_params, list) else set()
        raw_options = raw.get("model_options")
        model_options = dict(raw_options) if isinstance(raw_options, dict) else {}
        input_modalities = architecture.get("input_modalities")
        if "supports_vision" not in model_options and isinstance(input_modalities, list):
            model_options["supports_vision"] = "image" in [str(m).strip().lower() for m in input_modalities]
        if "supports_tools" not in model_options and supported_params:
            model_options["supports_tools"] = "tools" in supported_params
        context_val = int(
            raw.get("context")
            or raw.get("context_length")
            or raw.get("max_context_tokens")
            or raw.get("inputTokenLimit")
            or top_provider.get("context_length")
            or 0
        )
        max_output_val = int(
            raw.get("max_output")
            or raw.get("max_completion_tokens")
            or raw.get("outputTokenLimit")
            or top_provider.get("max_completion_tokens")
            or 0
        )
        selected_models.append({
            "id": model_id,
            "model_id": str(raw.get("model_id") or "").strip(),
            "provider_prefix": str(raw.get("provider_prefix") or "").strip(),
            "model_type": str(raw.get("model_type") or "").strip().lower(),
            "pricing_mode": str(raw.get("pricing_mode") or "").strip().lower(),
            "active": bool(raw["active"]) if isinstance(raw.get("active"), bool) else True,
            "model_options": model_options,
            "context": context_val,
            "max_output": max_output_val,
            "owned_by": str(raw.get("owned_by") or "").strip(),
            "supported_endpoint_types": [str(item).strip().lower() for item in endpoint_types if str(item).strip()],
            "pricing": raw.get("pricing") or {},
            "family": infer_family(model_id),
        })
    for extra_item in static_and_extra_models:
        if extra_item["id"] in seen_ids or matches_model_patterns(extra_item["id"], exclude_list):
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
    return selected_models
def sync_provider_models(
    manifest,
    env_file="",
    output_settings="",
    cache_file="",
    base_settings="",
    upstream="",
    max_context=0,
    refresh_if_stale=0,
    print_table=False,
    write_report="",
    allow_empty=False,
):
    provider_id = manifest["id"]
    paths = agy_providers.get_provider_paths(provider_id)
    effective_env = env_file or paths["env_file"]
    effective_output = output_settings or paths["settings_file"]
    effective_cache = cache_file or paths["cache_file"]
    effective_base = base_settings or agy_providers.get_base_agy_settings_path()
    resolved_env = agy_providers.resolve_provider_env(manifest, effective_env)
    now_ts = time.time()
    max_context_cap = resolve_max_context(max_context, resolved_env)
    max_output_cap = resolve_max_output_tokens(resolved_env)
    sync_timeout = resolve_sync_timeout(resolved_env)
    preferred_default_model = str(resolved_env.get("default_model") or "").strip()
    upstream_base = normalize_upstream_root(upstream or resolved_env["upstream_base"])
    static_models = parse_extra_models(manifest.get("static_models") or [])
    env_extra_models = parse_extra_models(resolved_env.get("extra_models", ""))
    configured_extra_models = env_extra_models + static_models
    include_models = parse_exclude_models(resolved_env.get("include_models", ""))
    exclude_models = parse_exclude_models(resolved_env.get("exclude_models", ""))
    filtered_extra = [item for item in configured_extra_models if not matches_model_patterns(item["id"], exclude_models)]
    extra_model_ids = [item["id"] for item in filtered_extra]
    extra_signature = compute_extra_models_signature(filtered_extra)
    if refresh_if_stale > 0 and is_cache_fresh(
        effective_cache,
        effective_output,
        refresh_if_stale,
        now_ts,
        max_context_cap,
        upstream_base,
        extra_model_ids,
        extra_signature,
        exclude_models,
        provider_id,
        include_models,
        max_output_cap,
        preferred_default_model,
    ):
        if print_table or write_report:
            with open(effective_cache, "r", encoding="utf-8") as handle:
                cached = json.load(handle)
            if print_table:
                print(render_models_table(cached.get("selected_models", []), upstream_base, provider_id))
            if write_report:
                write_survey_report(write_report, cached, now_ts)
        return 0
    api_key = resolved_env.get("api_key", "")
    if not api_key:
        print(f"ERROR: API key for provider '{provider_id}' is missing. Set it with 'agy provider set-key {provider_id}'.", file=sys.stderr)
        return 1
    models_path = str(manifest.get("models_path") if "models_path" in manifest else "/v1/models").strip()
    raw_models = []
    models_url = ""
    if models_path:
        if not models_path.startswith("/"):
            models_path = "/" + models_path
        models_url = f"{upstream_base}{models_path}"
        auth_header = manifest.get("auth_header") or "Authorization"
        auth_prefix = manifest.get("auth_prefix", "Bearer ")
        request_headers = dict(manifest.get("extra_headers") or {})
        request_headers[auth_header] = f"{auth_prefix}{api_key}"
        try:
            v1_payload = http_get_json(models_url, request_headers, sync_timeout)
        except urllib.error.HTTPError as err:
            print(f"ERROR: {models_url} returned HTTP {err.code}", file=sys.stderr)
            return 1
        except Exception as err:
            print(f"ERROR: Failed to fetch {models_url}: {err}", file=sys.stderr)
            return 1
        raw_models = v1_payload.get("data") or v1_payload.get("models") or []
    selected_models = normalize_catalog_entries(raw_models, configured_extra_models, exclude_models, include_models)
    if not selected_models and not allow_empty:
        existing_count = count_configured_models(effective_output)
        if existing_count > 0:
            print(
                f"ERROR: {models_url or provider_id} returned 0 models while {existing_count} models are already configured. "
                f"Keeping {effective_output} and {effective_cache} unchanged. Pass --allow-empty to overwrite.",
                file=sys.stderr,
            )
            return 2
    settings_payload = build_settings_payload(
        selected_models,
        effective_base,
        effective_output,
        max_context_cap,
        preferred_default_model=preferred_default_model,
    )
    agy_providers.write_json_atomic(effective_output, settings_payload)
    cache_payload = {
        "schema_version": SCHEMA_VERSION,
        "provider_id": provider_id,
        "generated_at": now_ts,
        "max_context_cap": max_context_cap,
        "max_output_cap": max_output_cap,
        "default_model": preferred_default_model,
        "upstream_base": upstream_base,
        "extra_model_ids": extra_model_ids,
        "extra_models_signature": extra_signature,
        "include_models": include_models,
        "exclude_models": exclude_models,
        "total_v1_models": len(selected_models),
        "selected_models": selected_models,
    }
    agy_providers.write_json_atomic(effective_cache, cache_payload)
    if print_table:
        print(render_models_table(selected_models, upstream_base, provider_id))
    if write_report:
        write_survey_report(write_report, cache_payload, now_ts)
    if not selected_models:
        print(f"WARNING: {models_url or provider_id} returned 0 models; check model subscriptions on this API key.", file=sys.stderr)
    return 0
def main():
    parser = argparse.ArgumentParser(description="Sync /v1/models for an Antigravity provider into its settings.json")
    parser.add_argument("--provider", default="vilao")
    parser.add_argument("--env-file", default="")
    parser.add_argument("--output-settings", default="")
    parser.add_argument("--cache-file", default="")
    parser.add_argument("--base-settings", default="")
    parser.add_argument("--upstream", default="")
    parser.add_argument("--max-context", type=int, default=0)
    parser.add_argument("--refresh-if-stale", type=int, default=0)
    parser.add_argument("--print-table", action="store_true")
    parser.add_argument("--write-report", default="")
    parser.add_argument("--allow-empty", action="store_true")
    args = parser.parse_args()
    providers = agy_providers.load_all_providers()
    manifest = providers.get(args.provider)
    if not manifest:
        print(f"ERROR: Unknown provider '{args.provider}'.", file=sys.stderr)
        return 1
    return sync_provider_models(
        manifest=manifest,
        env_file=args.env_file,
        output_settings=args.output_settings,
        cache_file=args.cache_file,
        base_settings=args.base_settings,
        upstream=args.upstream,
        max_context=args.max_context,
        refresh_if_stale=args.refresh_if_stale,
        print_table=args.print_table,
        write_report=args.write_report,
        allow_empty=args.allow_empty,
    )
if __name__ == "__main__":
    sys.exit(main())
