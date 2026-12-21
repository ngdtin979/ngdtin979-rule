#!/usr/bin/env python3
import argparse
import concurrent.futures
import datetime
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
HOME_DIR = os.path.expanduser("~")
DEFAULT_ENV_PATH = os.path.join(HOME_DIR, ".config", "agy-ckey-proxy", "env")
DEFAULT_OUTPUT_SETTINGS = os.path.join(HOME_DIR, ".config", "agy-ckey-proxy", "settings.json")
DEFAULT_CACHE_PATH = os.path.join(HOME_DIR, ".config", "agy-ckey-proxy", "deals_cache.json")
DEFAULT_BASE_SETTINGS = os.path.join(HOME_DIR, ".gemini", "antigravity-cli", "settings.json")
CKEY_API_MODELS_URL = "https://api.xah.io/v1/models"
CKEY_CATALOG_BASE_URL = "https://ckey.vn/ajax/llm-api-public-catalog"
CKEY_LEADERBOARD_URL = "https://ckey.vn/ajax/llm-api-public-leaderboard"
CKEY_CAPACITY_URL = "https://ckey.vn/ajax/provider-capacity"
EXCLUDED_KINDS = {"embed", "image", "video", "tts", "stt"}
EXCLUDED_NAME_PATTERNS = ("uncensored", "-jb", "jailbreak", "nsfw")
DEFAULT_MAX_CONTEXT = 256000
MIN_MAX_CONTEXT = 64000
MAX_MAX_CONTEXT = 1000000
SCHEMA_VERSION = 3
DEFAULT_MODEL_FAMILY = "gemini"
VIRTUAL_ORCHESTRATOR_MODEL = "ckey-orchestrator"
FALLBACK_PLANNER_MODEL = "thanhnhan9023/gemini-4-neon"
FALLBACK_EXECUTOR_MODEL = "thanhnhan9023/gemini-3.7-flash-high"
GUARANTEED_FALLBACK_IDS = (
    "sypham98/claude-opus-5",
    "rouyea98/claude-opus-5-5",
    "dungcsnd113/deepseek-v4.1-flash-1214",
    "levuphong2909/deepseek-v4.1-flash-1214",
    "sypham98/glm-5.3-flash",
)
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
def resolve_api_key(env_path):
    env_key = os.environ.get("CKEY_API_KEY", "").strip()
    if env_key:
        return env_key
    file_values = load_env_file(env_path)
    return file_values.get("CKEY_API_KEY", "").strip()
def resolve_max_context(cli_value, env_path):
    if cli_value and cli_value > 0:
        return min(max(int(cli_value), MIN_MAX_CONTEXT), MAX_MAX_CONTEXT)
    raw = os.environ.get("AGY_CKEY_MAX_CONTEXT", "").strip() or load_env_file(env_path).get("AGY_CKEY_MAX_CONTEXT", "").strip()
    if raw:
        try:
            return min(max(int(raw), MIN_MAX_CONTEXT), MAX_MAX_CONTEXT)
        except ValueError:
            pass
    return DEFAULT_MAX_CONTEXT
def resolve_model_family(cli_value, env_path):
    raw = str(cli_value or "").strip()
    if not raw:
        raw = os.environ.get("AGY_CKEY_MODEL_FAMILY", "").strip() or load_env_file(env_path).get("AGY_CKEY_MODEL_FAMILY", "").strip()
    if not raw:
        return DEFAULT_MODEL_FAMILY
    return raw.lower()
def http_get_json(url, headers=None, timeout_seconds=20):
    request_headers = {"User-Agent": "agy-ckey-deals-filler/1.0"}
    if headers:
        request_headers.update(headers)
    request = urllib.request.Request(url, headers=request_headers, method="GET")
    with urllib.request.urlopen(request, timeout=timeout_seconds) as response:
        payload = response.read().decode("utf-8", "replace")
    return json.loads(payload)
def parse_catalog_cards(cards_html):
    parsed = {}
    for card_html in re.findall(r"<article\b[^>]*>.*?</article>", cards_html, flags=re.S):
        attrs = dict(re.findall(r'data-([a-z0-9-]+)="([^"]*)"', card_html[:1800]))
        model_id = attrs.get("model", "").strip()
        if not model_id:
            continue
        identity_match = re.search(r'apiai-identity-score">([^<]+)<', card_html)
        identity_score = None
        if identity_match:
            score_text = identity_match.group(1).replace("%", "").strip()
            try:
                identity_score = float(score_text)
            except ValueError:
                identity_score = None
        has_capability_panel = "cap-wrap" in card_html
        if has_capability_panel:
            supports_tools = bool(re.search(r'Gọi function</span><svg class="cap-check', card_html))
            supports_vision = bool(re.search(r'Đọc ảnh</span><svg class="cap-check', card_html))
            supports_json = bool(re.search(r'JSON mode</span><svg class="cap-check', card_html))
        else:
            supports_tools = True
            supports_vision = None
            supports_json = True
        supported_paths = {item.strip() for item in attrs.get("supported-paths", "").split(",") if item.strip()}
        success_rate = None
        uptime_rate = None
        try:
            if attrs.get("success"):
                success_rate = float(attrs["success"])
        except ValueError:
            success_rate = None
        try:
            if attrs.get("uptime"):
                uptime_rate = float(attrs["uptime"])
        except ValueError:
            uptime_rate = None
        parsed[model_id] = {
            "family": attrs.get("family", ""),
            "pricing_type": attrs.get("pricing", ""),
            "kinds": attrs.get("kinds", ""),
            "supported_paths": sorted(supported_paths),
            "supports_gemini": "gemini" in supported_paths,
            "supports_tools": supports_tools,
            "supports_vision": supports_vision,
            "supports_json": supports_json,
            "success_rate": success_rate,
            "uptime_rate": uptime_rate,
            "identity_score": identity_score,
            "featured": attrs.get("featured") == "1",
        }
    return parsed
def fetch_catalog_metadata(model_family=DEFAULT_MODEL_FAMILY):
    if model_family == "gemini":
        merged = {}
        try:
            first_payload = http_get_json(f"{CKEY_CATALOG_BASE_URL}?family=gemini&per_page=100", timeout_seconds=12)
            merged.update(parse_catalog_cards(first_payload.get("cards_html", "")))
            page_count = int(first_payload.get("page_count") or 1)
            if page_count > 1:
                extra_pages = range(2, min(page_count, 3) + 1)
                with concurrent.futures.ThreadPoolExecutor(max_workers=2) as executor:
                    futures = [executor.submit(http_get_json, f"{CKEY_CATALOG_BASE_URL}?family=gemini&per_page=100&page={page}", None, 12) for page in extra_pages]
                    for future in concurrent.futures.as_completed(futures):
                        try:
                            payload = future.result()
                            merged.update(parse_catalog_cards(payload.get("cards_html", "")))
                        except Exception:
                            continue
        except Exception:
            pass
        return merged
    queries = [
        f"{CKEY_CATALOG_BASE_URL}?sale=1&per_page=100",
        f"{CKEY_CATALOG_BASE_URL}?free=1&per_page=100",
        f"{CKEY_CATALOG_BASE_URL}?pricing=request&cap=tool_calls&per_page=100",
        f"{CKEY_CATALOG_BASE_URL}?cap=tool_calls&family=claude&per_page=60",
        f"{CKEY_CATALOG_BASE_URL}?cap=tool_calls&family=deepseek&per_page=60",
        f"{CKEY_CATALOG_BASE_URL}?cap=tool_calls&family=gemini&per_page=40",
        f"{CKEY_CATALOG_BASE_URL}?cap=tool_calls&family=glm&per_page=40",
    ]
    merged = {}
    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as executor:
        futures = {executor.submit(http_get_json, url, None, 12): url for url in queries}
        for future in concurrent.futures.as_completed(futures):
            try:
                payload = future.result()
                cards = parse_catalog_cards(payload.get("cards_html", ""))
                for model_id, info in cards.items():
                    merged[model_id] = info
            except Exception:
                continue
    return merged
def fetch_leaderboards():
    models_map = {}
    providers_rows = []
    models_rows = []
    try:
        models_payload = http_get_json(f"{CKEY_LEADERBOARD_URL}?tab=models", timeout_seconds=15)
        models_rows = models_payload.get("rows", []) or []
        for row in models_rows:
            name = row.get("name") or row.get("slug") or ""
            if name:
                models_map[name] = row
    except Exception:
        pass
    try:
        providers_payload = http_get_json(f"{CKEY_LEADERBOARD_URL}?tab=providers", timeout_seconds=15)
        providers_rows = providers_payload.get("rows", []) or []
    except Exception:
        pass
    return models_map, models_rows, providers_rows
def fetch_capacity_for_models(model_ids):
    results = {}
    if not model_ids:
        return results
    def query_one(model_id):
        url = f"{CKEY_CAPACITY_URL}?model={urllib.parse.quote(model_id, safe='')}"
        payload = http_get_json(url, timeout_seconds=8)
        return model_id, payload.get("metric", {})
    with concurrent.futures.ThreadPoolExecutor(max_workers=6) as executor:
        futures = [executor.submit(query_one, model_id) for model_id in model_ids[:20]]
        for future in concurrent.futures.as_completed(futures):
            try:
                model_id, metric = future.result()
                if isinstance(metric, dict) and metric:
                    results[model_id] = metric
            except Exception:
                continue
    return results
def infer_family(model_id, catalog_info):
    if catalog_info and catalog_info.get("family"):
        return catalog_info["family"]
    lowered = model_id.lower()
    if "hy4" in lowered or "hunyuan" in lowered:
        return "hunyuan"
    for family in ("claude", "deepseek", "gemini", "gpt", "qwen", "glm", "kimi", "grok"):
        if family in lowered:
            return family
    return "other"
def is_excluded_model(model_id, catalog_info, include_all):
    lowered = model_id.lower()
    if not include_all:
        for pattern in EXCLUDED_NAME_PATTERNS:
            if pattern in lowered:
                return True
    if catalog_info:
        kinds = {item.strip() for item in catalog_info.get("kinds", "").split(",") if item.strip()}
        if kinds and kinds.issubset(EXCLUDED_KINDS):
            return True
        if not catalog_info.get("supports_gemini", True):
            return True
        if not catalog_info.get("supports_tools", True):
            return True
        success_rate = catalog_info.get("success_rate")
        if success_rate is not None and success_rate < 95.0:
            return True
    else:
        for bad_token in ("embed", "whisper", "tts", "stt", "dall-e", "flux", "imagen", "sora", "veo", "kling", "wan"):
            if bad_token in lowered:
                return True
    return False
def format_vnd_compact(amount):
    value = float(amount)
    if value <= 0:
        return "0d"
    if value >= 1000:
        return f"{int(round(value))}d"
    if value >= 10:
        formatted = f"{value:.1f}".rstrip("0").rstrip(".")
        return f"{formatted}d"
    formatted = f"{value:.2f}".rstrip("0").rstrip(".")
    return f"{formatted}d"
def get_pure_per_request_price(pricing):
    if not isinstance(pricing, dict):
        return None
    input_price = pricing.get("input")
    output_price = pricing.get("output")
    has_input_fee = input_price is not None and float(input_price) > 0
    has_output_fee = output_price is not None and float(output_price) > 0
    per_request = pricing.get("per_request")
    if per_request is not None and float(per_request) > 0 and not has_input_fee:
        return float(per_request)
    min_charge = pricing.get("min_charge_per_request")
    if min_charge is not None and float(min_charge) > 0 and not has_input_fee and not has_output_fee:
        return float(min_charge)
    return None
def is_verified_per_request_candidate(item):
    price = item.get("per_request_price")
    if price is None or price <= 0 or price > 60.0:
        return False
    catalog_info = item.get("catalog", {}) or {}
    if not catalog_info:
        return False
    if not catalog_info.get("supports_gemini", False) or not catalog_info.get("supports_tools", False):
        return False
    success_rate = catalog_info.get("success_rate")
    if success_rate is not None and float(success_rate) < 95.0:
        return False
    return True
def discount_sort_key(item):
    return (-item["active_sale_percent"], -item["score"], item["id"])
def menu_sort_key(item):
    per_req_price = item.get("per_request_price")
    if per_req_price is not None:
        return (0, per_req_price, -item["active_sale_percent"], -item["score"], item["id"])
    return (1, -item["active_sale_percent"], -item["score"], 0.0, item["id"])
def price_asc_sort_key(item):
    pricing = item.get("pricing", {}) or {}
    per_req = item.get("per_request_price")
    input_price = pricing.get("input")
    output_price = pricing.get("output")
    min_charge = pricing.get("min_charge_per_request")
    if per_req is not None:
        return (1, float(per_req), -item["active_sale_percent"], -item["score"], item["id"])
    if input_price is not None and float(input_price) > 0:
        return (2, float(input_price), float(output_price or 0.0), float(min_charge or 0.0), item["id"])
    if min_charge is not None and float(min_charge) > 0:
        return (1, float(min_charge), -item["active_sale_percent"], -item["score"], item["id"])
    return (0, 0.0, 0.0, 0.0, item["id"])
def pick_best_planner_model(selected_models, fallback_model):
    for item in selected_models:
        if item.get("family") == "claude":
            return item["id"]
    tier_order = (("neon", 0), ("carbon", 1), ("argon", 2), ("hydrogen", 3), ("helium", 4), ("pro", 5))
    eligible = []
    for item in selected_models:
        per_req = item.get("per_request_price")
        pricing = item.get("pricing", {}) or {}
        input_price = pricing.get("input")
        if per_req is not None and float(per_req) > 100.0:
            continue
        if per_req is None and input_price is not None and float(input_price) > 5000.0:
            continue
        lowered = item["id"].lower()
        tier_rank = 6
        for token, rank in tier_order:
            if token in lowered:
                tier_rank = rank
                break
        eligible.append((tier_rank, price_asc_sort_key(item), item["id"]))
    if eligible:
        eligible.sort(key=lambda row: (row[0], row[1]))
        return eligible[0][2]
    if selected_models:
        return selected_models[0]["id"]
    return fallback_model
def format_remaining_time(sale_ends_at, now_ts):
    if not sale_ends_at or sale_ends_at <= 0:
        return "Khong gioi han"
    remaining = int(sale_ends_at - now_ts)
    if remaining <= 0:
        return "Het han"
    days, rem = divmod(remaining, 86400)
    hours, rem = divmod(rem, 3600)
    minutes, _ = divmod(rem, 60)
    if days > 0:
        return f"{days}d {hours}h"
    if hours > 0:
        return f"{hours}h {minutes}m"
    return f"{minutes}m"
def score_candidate(entry, now_ts):
    pricing = entry.get("pricing", {}) or {}
    sale_percent = float(pricing.get("sale_percent") or 0)
    sale_ends_at = int(pricing.get("sale_ends_at") or 0)
    if sale_ends_at > 0 and sale_ends_at <= now_ts:
        sale_percent = 0.0
    catalog_info = entry.get("catalog", {}) or {}
    leaderboard_info = entry.get("leaderboard", {}) or {}
    family = entry.get("family", "other")
    family_weight = {
        "claude": 35.0,
        "deepseek": 30.0,
        "gemini": 20.0,
        "gpt": 18.0,
        "glm": 15.0,
        "qwen": 14.0,
    }.get(family, 5.0)
    success_rate = float(catalog_info.get("success_rate") or leaderboard_info.get("success_rate") or 95.0)
    uptime_rate = float(catalog_info.get("uptime_rate") or 98.0)
    rank_bonus = max(0.0, 20.0 - float(leaderboard_info.get("rank") or 20))
    value_bonus = 0.0
    per_request = pricing.get("per_request")
    input_price = pricing.get("input")
    if per_request is not None and float(per_request) > 0:
        per_req_val = float(per_request)
        if per_req_val <= 5.0:
            value_bonus += 25.0
        elif per_req_val <= 15.0:
            value_bonus += 15.0
    elif input_price is not None:
        in_val = float(input_price)
        if in_val <= 1000.0:
            value_bonus += 25.0
        elif in_val <= 3000.0:
            value_bonus += 15.0
        elif in_val >= 8000.0:
            value_bonus -= 20.0
    else:
        min_charge = pricing.get("min_charge_per_request")
        if min_charge is not None and float(min_charge) > 0:
            min_charge_val = float(min_charge)
            if min_charge_val <= 5.0:
                value_bonus += 25.0
            elif min_charge_val <= 15.0:
                value_bonus += 15.0
    cache_read = pricing.get("cache_read")
    if cache_read is not None and float(cache_read) <= 500.0:
        value_bonus += 8.0
    return sale_percent * 1.4 + family_weight + (success_rate - 90.0) * 1.5 + (uptime_rate - 95.0) + rank_bonus + value_bonus
def select_curated_models(candidates, limit, model_family=DEFAULT_MODEL_FAMILY):
    if model_family != "all":
        ordered = sorted(candidates, key=price_asc_sort_key)
        return ordered[:limit]
    selected = []
    seen = set()
    def add_if_valid(item):
        model_id = item["id"]
        if model_id in seen or len(selected) >= limit:
            return False
        seen.add(model_id)
        selected.append(item)
        return True
    by_id = {item["id"]: item for item in candidates}
    per_req_verified = [item for item in candidates if is_verified_per_request_candidate(item)]
    per_req_verified.sort(key=lambda item: (item["per_request_price"], -item["score"], item["id"]))
    per_req_quota = min(8, max(1, limit - 6)) if limit >= 10 else limit
    provider_counts = {}
    for item in per_req_verified:
        if len(selected) >= per_req_quota:
            break
        provider_name = item["id"].split("/", 1)[0] if "/" in item["id"] else item["id"]
        if provider_counts.get(provider_name, 0) >= 2:
            continue
        if add_if_valid(item):
            provider_counts[provider_name] = provider_counts.get(provider_name, 0) + 1
    token_candidates = [item for item in candidates if item.get("per_request_price") is None]
    token_candidates.sort(key=discount_sort_key)
    claude_deals = [item for item in token_candidates if item["family"] == "claude" and item["active_sale_percent"] > 0]
    other_deals = [item for item in token_candidates if item["family"] != "claude" and item["active_sale_percent"] > 0]
    for item in claude_deals[:3]:
        add_if_valid(item)
    for item in other_deals[:3]:
        add_if_valid(item)
    for fallback_id in GUARANTEED_FALLBACK_IDS:
        if fallback_id in by_id:
            add_if_valid(by_id[fallback_id])
    for item in per_req_verified:
        if len(selected) >= limit:
            break
        add_if_valid(item)
    for item in token_candidates:
        if len(selected) >= limit:
            break
        add_if_valid(item)
    selected.sort(key=menu_sort_key)
    return selected
def build_custom_model_entry(item, rank, rank_width, max_context_cap):
    model_id = item["id"]
    pricing = item.get("pricing", {}) or {}
    sale_percent = item["active_sale_percent"]
    per_request = pricing.get("per_request")
    input_price = pricing.get("input")
    min_charge = pricing.get("min_charge_per_request")
    if per_request is not None and float(per_request) > 0:
        price_tag = f"{format_vnd_compact(per_request)}/req"
    elif input_price is not None and float(input_price) > 0:
        price_tag = f"{format_vnd_compact(input_price)}/1M"
    elif min_charge is not None and float(min_charge) > 0:
        price_tag = f"{format_vnd_compact(min_charge)}/req"
    else:
        price_tag = "free"
    rank_text = f"{rank:0{rank_width}d}"
    if sale_percent > 0:
        label = f"CKEY {rank_text} [-{int(sale_percent)}% | {price_tag}] {model_id}"
    else:
        label = f"CKEY {rank_text} [{price_tag}] {model_id}"
    raw_context = int(item.get("context") or 0)
    base_context = raw_context if raw_context >= MIN_MAX_CONTEXT else 128000
    max_tokens = min(base_context, max_context_cap)
    catalog_info = item.get("catalog", {}) or {}
    raw_vision = catalog_info.get("supports_vision")
    supports_vision = bool(raw_vision) if raw_vision is not None else (item["family"] in ("claude", "gemini", "gpt"))
    key_slug = f"ckey-{rank_text}-" + re.sub(r"[^a-zA-Z0-9._-]+", "-", model_id).strip("-")
    return key_slug, {
        "modelName": f"gemini-api://{model_id}",
        "label": label,
        "maxTokens": max_tokens,
        "toolFormatterType": "TOOL_FORMATTER_TYPE_NONE",
        "modelFeatures": {
            "supportsImages": supports_vision,
            "supportsVideo": False,
            "supportsPdf": supports_vision,
            "supportsAudio": False,
            "supportsToolCalls": True,
            "supportsThinking": True,
            "zeroShotCapable": True,
        },
    }
def resolve_orchestrator_entry(selected_models, per_request_models, env_path, max_context_cap):
    file_values = load_env_file(env_path)
    def pick_env(name):
        return os.environ.get(name, "").strip() or file_values.get(name, "").strip()
    by_id = {}
    for entry in per_request_models + selected_models:
        entry_id = str(entry.get("id") or "").strip()
        if entry_id and entry_id not in by_id:
            by_id[entry_id] = entry
    planner_id = pick_env("AGY_CKEY_ORCHESTRATOR_PLANNER") or pick_env("AGY_CKEY_PRO_MODEL")
    if not planner_id:
        planner_id = pick_best_planner_model(selected_models, FALLBACK_PLANNER_MODEL)
    executor_id = pick_env("AGY_CKEY_ORCHESTRATOR_EXECUTOR") or pick_env("AGY_CKEY_FLASH_MODEL")
    if not executor_id:
        if per_request_models:
            executor_id = per_request_models[0]["id"]
        else:
            for item in selected_models:
                if item.get("per_request_price") is not None:
                    executor_id = item["id"]
                    break
    if not executor_id:
        executor_id = selected_models[0]["id"] if selected_models else FALLBACK_EXECUTOR_MODEL
    planner_ctx = int((by_id.get(planner_id) or {}).get("context") or 0)
    executor_ctx = int((by_id.get(executor_id) or {}).get("context") or 0)
    planner_base = planner_ctx if planner_ctx >= MIN_MAX_CONTEXT else 128000
    executor_base = executor_ctx if executor_ctx >= MIN_MAX_CONTEXT else 128000
    max_tokens = min(planner_base, executor_base, max_context_cap)
    label = f"CKEY 00 [ORCHESTRATOR] {planner_id} -> {executor_id}"
    return planner_id, executor_id, "ckey-00-orchestrator", {
        "modelName": f"gemini-api://{VIRTUAL_ORCHESTRATOR_MODEL}",
        "label": label,
        "maxTokens": max_tokens,
        "toolFormatterType": "TOOL_FORMATTER_TYPE_NONE",
        "modelFeatures": {
            "supportsImages": True,
            "supportsVideo": False,
            "supportsPdf": True,
            "supportsAudio": False,
            "supportsToolCalls": True,
            "supportsThinking": True,
            "zeroShotCapable": True,
        },
    }
def build_settings_payload(selected_models, per_request_models, base_settings_path, output_settings_path, env_path, max_context_cap):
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
    planner_id, executor_id, orch_key, orch_entry = resolve_orchestrator_entry(selected_models, per_request_models, env_path, max_context_cap)
    custom_models[orch_key] = orch_entry
    default_label = ""
    first_model_label = ""
    rank_width = max(2, len(str(len(selected_models))))
    for rank, item in enumerate(selected_models, 1):
        key_slug, model_entry = build_custom_model_entry(item, rank, rank_width, max_context_cap)
        custom_models[key_slug] = model_entry
        if not first_model_label:
            first_model_label = model_entry["label"]
        if not default_label and item.get("per_request_price") is not None:
            default_label = model_entry["label"]
    if existing_model.startswith("CKEY 00 [ORCHESTRATOR]"):
        default_label = orch_entry["label"]
    elif not default_label and first_model_label:
        default_label = first_model_label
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
    return merged, {"planner": planner_id, "executor": executor_id, "label": orch_entry["label"]}
def write_json_atomic(path, payload):
    parent = os.path.dirname(path)
    if parent:
        os.makedirs(parent, exist_ok=True)
    tmp_path = f"{path}.tmp.{os.getpid()}"
    with open(tmp_path, "w", encoding="utf-8") as handle:
        json.dump(payload, handle, indent=2, ensure_ascii=False)
        handle.write("\n")
    os.replace(tmp_path, path)
def is_cache_fresh(cache_path, output_settings_path, max_age_seconds, now_ts, expected_max_context, expected_model_family=DEFAULT_MODEL_FAMILY):
    if max_age_seconds <= 0 or not os.path.isfile(cache_path) or not os.path.isfile(output_settings_path):
        return False
    try:
        with open(cache_path, "r", encoding="utf-8") as handle:
            cache = json.load(handle)
        if int(cache.get("schema_version") or 0) != SCHEMA_VERSION:
            return False
        if int(cache.get("max_context_cap") or 0) != int(expected_max_context):
            return False
        if str(cache.get("model_family") or "").strip().lower() != expected_model_family:
            return False
        generated_at = float(cache.get("generated_at", 0))
        if now_ts - generated_at > max_age_seconds:
            return False
        for item in cache.get("selected_models", []):
            ends_at = int(item.get("pricing", {}).get("sale_ends_at") or 0)
            if ends_at > 0 and ends_at <= now_ts:
                return False
        with open(output_settings_path, "r", encoding="utf-8") as handle:
            settings_data = json.load(handle)
        if "ckey-00-orchestrator" not in settings_data.get("customModelsConfig", {}).get("customModels", {}):
            return False
        return bool(cache.get("selected_models"))
    except Exception:
        return False
def render_deals_table(selected_models, now_ts, orchestrator_info=None):
    lines = [
        "CKEY Active Deals & Curated Models for agy-ckey",
    ]
    if isinstance(orchestrator_info, dict) and orchestrator_info.get("planner") and orchestrator_info.get("executor"):
        lines.append(f"Orchestrator (CKEY 00): planner={orchestrator_info['planner']} -> executor={orchestrator_info['executor']}")
    lines.extend([
        "# | Model | Sale | Price | CacheRead | Success/Uptime | p50/p95 | Remaining",
        "--- | --- | --- | --- | --- | --- | --- | ---",
    ])
    for rank, item in enumerate(selected_models, 1):
        pricing = item.get("pricing", {}) or {}
        sale = f"-{int(item['active_sale_percent'])}%" if item["active_sale_percent"] > 0 else "0%"
        per_request = pricing.get("per_request")
        input_price = pricing.get("input")
        min_charge = pricing.get("min_charge_per_request")
        if per_request is not None and float(per_request) > 0:
            price = f"{format_vnd_compact(per_request)}/req"
        elif input_price is not None and float(input_price) > 0:
            price = f"{format_vnd_compact(input_price)}/{format_vnd_compact(pricing.get('output', 0))}"
        elif min_charge is not None and float(min_charge) > 0:
            price = f"{format_vnd_compact(min_charge)}/req"
        else:
            price = "free"
        cache_read = format_vnd_compact(pricing["cache_read"]) if pricing.get("cache_read") is not None else "-"
        cat = item.get("catalog", {}) or {}
        succ = f"{cat['success_rate']:.1f}%" if cat.get("success_rate") is not None else "-"
        up = f"{cat['uptime_rate']:.1f}%" if cat.get("uptime_rate") is not None else "-"
        cap = item.get("capacity", {}) or {}
        lat = f"{int(cap['p50_latency_ms'])}/{int(cap['p95_latency_ms'])}ms" if cap.get("p50_latency_ms") else "-"
        rem = format_remaining_time(pricing.get("sale_ends_at"), now_ts) if item["active_sale_percent"] > 0 else "-"
        lines.append(f"{rank} | {item['id']} | {sale} | {price} | {cache_read} | {succ}/{up} | {lat} | {rem}")
    return "\n".join(lines)
def write_survey_report(report_path, cache_data, now_ts):
    utc_str = datetime.datetime.fromtimestamp(now_ts, tz=datetime.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    active_deals = cache_data.get("active_deals", [])
    selected_models = cache_data.get("selected_models", [])
    lb_models = cache_data.get("leaderboard_models", [])[:10]
    lb_providers = cache_data.get("leaderboard_providers", [])[:10]
    lines = [
        "# Bao cao Khao sat CKEY & Danh sach Uu dai Live",
        "",
        f"Cap nhat luc: `{utc_str}` | Tong model tren `/v1/models`: `{cache_data.get('total_v1_models', 0)}` | Model dang giam gia hop le: `{len(active_deals)}`",
        "",
        "## 1. Kien truc Ket noi `agy` <-> CKEY",
        "",
        "- Endpoint goc CKEY: `https://api.xah.io/v1beta/models/<provider>/<model>:streamGenerateContent?alt=sse` (xac thuc `Authorization: Bearer <CKEY_API_KEY>`).",
        "- Ly do can proxy chuan hoa (`127.0.0.1:18789`): `agy 1.6.1` gui tool schema trong `parametersJsonSchema` (JSON Schema Draft 2020-12) va gui ket qua tool `functionResponse` voi `role: \"model\"`. Proxy noi bo chuyen `parametersJsonSchema` -> `parameters`, loai bo tu khoa khong tuong thich, chuan hoa `role: \"user\"` cho `functionResponse` va giu nguyen streaming SSE + prompt caching.",
        "- Nguon du lieu live da xac minh:",
        "  - `https://api.xah.io/v1/models` (JSON gia, `sale_percent`, `sale_ends_at`, `cache_read`, `context`)",
        "  - `https://ckey.vn/ajax/llm-api-public-catalog` (card catalog, `supported-paths`, `uptime`, `success`, `identity_score`, `capabilities`)",
        "  - `https://ckey.vn/ajax/llm-api-public-leaderboard?tab=models|providers` (bang xep hang 24h)",
        "  - `https://ckey.vn/ajax/provider-capacity?model=<slug>` (do tre `p50`/`p95`, `peak_rps_1s` 7 ngay)",
        "  - `wss://ckey.vn/ws/live` (live map WebSocket)",
        "",
        "## 2. Cac Model Da Tu dong Dien vao `agy-ckey` (Uu tien `/req` tu be den lon, sau do uu dai `/1M`)",
        "",
        "| Hang | Model | Giam gia | Gia (VND) | Cache doc | Success / Uptime | Latency p50 / p95 | Het han uu dai |",
        "| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |",
    ]
    for rank, item in enumerate(selected_models, 1):
        pricing = item.get("pricing", {}) or {}
        sale = f"-{int(item['active_sale_percent'])}%" if item["active_sale_percent"] > 0 else "0%"
        per_request = pricing.get("per_request")
        input_price = pricing.get("input")
        min_charge = pricing.get("min_charge_per_request")
        if per_request is not None and float(per_request) > 0:
            price = f"{format_vnd_compact(per_request)} / req"
        elif input_price is not None and float(input_price) > 0:
            price = f"{format_vnd_compact(input_price)} / {format_vnd_compact(pricing.get('output', 0))} per 1M"
        elif min_charge is not None and float(min_charge) > 0:
            price = f"{format_vnd_compact(min_charge)} / req"
        else:
            price = "free"
        cache_read = f"{format_vnd_compact(pricing['cache_read'])} / 1M" if pricing.get("cache_read") is not None else "-"
        cat = item.get("catalog", {}) or {}
        succ = f"{cat['success_rate']:.1f}%" if cat.get("success_rate") is not None else "-"
        up = f"{cat['uptime_rate']:.1f}%" if cat.get("uptime_rate") is not None else "-"
        cap = item.get("capacity", {}) or {}
        lat = f"{int(cap['p50_latency_ms'])}ms / {int(cap['p95_latency_ms'])}ms" if cap.get("p50_latency_ms") else "-"
        rem = format_remaining_time(pricing.get("sale_ends_at"), now_ts) if item["active_sale_percent"] > 0 else "-"
        lines.append(f"| {rank} | `{item['id']}` | {sale} | {price} | {cache_read} | {succ} / {up} | {lat} | {rem} |")
    lines.extend([
        "",
        "## 3. Top Bang xep hang 24h (`ckey.vn/leaderboard`)",
        "",
        "### Top Models",
        "",
        "| Hang | Model | Requests | Total Tokens | Success |",
        "| :--- | :--- | :--- | :--- | :--- |",
    ])
    for row in lb_models:
        lines.append(f"| {row.get('rank', '-')} | `{row.get('name', '-')}` | {row.get('requests', 0)} | {row.get('total_tokens', 0)} | {row.get('success_rate', '-')}% |")
    lines.extend([
        "",
        "### Top Providers",
        "",
        "| Hang | Provider | Active Models | Requests | Success |",
        "| :--- | :--- | :--- | :--- | :--- |",
    ])
    for row in lb_providers:
        lines.append(f"| {row.get('rank', '-')} | `{row.get('name', '-')}` | {row.get('active_model_count', 0)} | {row.get('requests', 0)} | {row.get('success_rate', '-')}% |")
    parent = os.path.dirname(report_path)
    if parent:
        os.makedirs(parent, exist_ok=True)
    with open(report_path, "w", encoding="utf-8") as handle:
        handle.write("\n".join(lines) + "\n")
def main():
    parser = argparse.ArgumentParser(description="Auto-fill CKEY deals into agy-ckey settings.json")
    parser.add_argument("--env-file", default=DEFAULT_ENV_PATH)
    parser.add_argument("--output-settings", default=DEFAULT_OUTPUT_SETTINGS)
    parser.add_argument("--cache-file", default=DEFAULT_CACHE_PATH)
    parser.add_argument("--base-settings", default=DEFAULT_BASE_SETTINGS)
    parser.add_argument("--limit", type=int, default=20)
    parser.add_argument("--family", default="")
    parser.add_argument("--max-context", type=int, default=0)
    parser.add_argument("--refresh-if-stale", type=int, default=0)
    parser.add_argument("--fast-sync", action="store_true")
    parser.add_argument("--include-all", action="store_true")
    parser.add_argument("--print-table", action="store_true")
    parser.add_argument("--write-report", default="")
    args = parser.parse_args()
    now_ts = time.time()
    max_context_cap = resolve_max_context(args.max_context, args.env_file)
    model_family = resolve_model_family(args.family, args.env_file)
    if args.refresh_if_stale > 0 and is_cache_fresh(args.cache_file, args.output_settings, args.refresh_if_stale, now_ts, max_context_cap, model_family):
        if args.print_table or args.write_report:
            with open(args.cache_file, "r", encoding="utf-8") as handle:
                cached = json.load(handle)
            if args.print_table:
                print(render_deals_table(cached.get("selected_models", []), now_ts, cached.get("orchestrator")))
            if args.write_report:
                write_survey_report(args.write_report, cached, now_ts)
        return 0
    api_key = resolve_api_key(args.env_file)
    if not api_key:
        print(f"ERROR: CKEY_API_KEY is missing. Set it in env or {args.env_file}.", file=sys.stderr)
        return 1
    try:
        with concurrent.futures.ThreadPoolExecutor(max_workers=3) as executor:
            v1_future = executor.submit(http_get_json, CKEY_API_MODELS_URL, {"Authorization": f"Bearer {api_key}"}, 15)
            cat_future = executor.submit(fetch_catalog_metadata, model_family)
            lb_future = None if args.fast_sync else executor.submit(fetch_leaderboards)
            v1_payload = v1_future.result()
            catalog_map = cat_future.result()
            if lb_future is not None:
                lb_models_map, lb_models_rows, lb_providers_rows = lb_future.result()
            else:
                lb_models_map, lb_models_rows, lb_providers_rows = {}, [], []
    except urllib.error.HTTPError as err:
        print(f"ERROR: CKEY /v1/models returned HTTP {err.code}", file=sys.stderr)
        return 1
    except Exception as err:
        print(f"ERROR: Failed to fetch CKEY /v1/models: {err}", file=sys.stderr)
        return 1
    raw_models = v1_payload.get("data", []) or []
    candidates = []
    for raw in raw_models:
        model_id = raw.get("id", "").strip()
        if not model_id:
            continue
        catalog_info = catalog_map.get(model_id, {})
        if is_excluded_model(model_id, catalog_info, args.include_all):
            continue
        family = infer_family(model_id, catalog_info)
        if model_family != "all":
            if family != model_family:
                continue
            if model_family == "gemini" and "gemini" not in model_id.lower():
                continue
        pricing = raw.get("pricing", {}) or {}
        sale_percent = float(pricing.get("sale_percent") or 0)
        sale_ends_at = int(pricing.get("sale_ends_at") or 0)
        active_sale_percent = sale_percent if (sale_percent > 0 and (sale_ends_at == 0 or sale_ends_at > now_ts)) else 0.0
        entry = {
            "id": model_id,
            "context": int(raw.get("context") or 0),
            "max_output": int(raw.get("max_output") or 0),
            "pricing": pricing,
            "per_request_price": get_pure_per_request_price(pricing),
            "active_sale_percent": active_sale_percent,
            "family": family,
            "catalog": catalog_info,
            "leaderboard": lb_models_map.get(model_id, {}),
        }
        entry["score"] = score_candidate(entry, now_ts)
        candidates.append(entry)
    candidates.sort(key=price_asc_sort_key if model_family != "all" else menu_sort_key)
    selected_models = select_curated_models(candidates, max(1, args.limit), model_family)
    per_request_models = [item for item in candidates if is_verified_per_request_candidate(item)]
    per_request_models.sort(key=lambda item: (item["per_request_price"], -item["score"], item["id"]))
    if not args.fast_sync:
        capacity_map = fetch_capacity_for_models([item["id"] for item in selected_models])
        for item in selected_models:
            if item["id"] in capacity_map:
                item["capacity"] = capacity_map[item["id"]]
    settings_payload, orchestrator_info = build_settings_payload(selected_models, per_request_models, args.base_settings, args.output_settings, args.env_file, max_context_cap)
    write_json_atomic(args.output_settings, settings_payload)
    active_deals = [item for item in candidates if item["active_sale_percent"] > 0]
    active_deals.sort(key=discount_sort_key)
    cache_payload = {
        "schema_version": SCHEMA_VERSION,
        "generated_at": now_ts,
        "max_context_cap": max_context_cap,
        "model_family": model_family,
        "total_v1_models": len(raw_models),
        "orchestrator": orchestrator_info,
        "selected_models": selected_models,
        "per_request_models": per_request_models[:30],
        "active_deals": active_deals[:50],
        "leaderboard_models": lb_models_rows,
        "leaderboard_providers": lb_providers_rows,
    }
    write_json_atomic(args.cache_file, cache_payload)
    if args.print_table:
        print(render_deals_table(selected_models, now_ts, orchestrator_info))
    if args.write_report:
        write_survey_report(args.write_report, cache_payload, now_ts)
    return 0
if __name__ == "__main__":
    sys.exit(main())