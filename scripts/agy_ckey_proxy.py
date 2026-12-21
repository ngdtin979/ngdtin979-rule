#!/usr/bin/env python3
import email.utils
import http.server
import json
import os
import random
import re
import signal
import socket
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
DEFAULT_UPSTREAM_TIMEOUT = 300
DEFAULT_COOLDOWN_SECONDS = 60
DEFAULT_MAX_RETRY_WAIT = 45
DEFAULT_MIN_INTERVAL_MS = 0
MAX_FAILOVER_CANDIDATES = 5
RETRYABLE_STATUS_CODES = {429, 502, 503, 504}
TRANSIENT_BACKOFF_SECONDS = (1.5, 3.5)
RATE_LIMIT_BACKOFF_SECONDS = (4.0, 10.0, 20.0)
MAX_RECENT_ERRORS = 20
VIRTUAL_ORCHESTRATOR_MODEL = "ckey-orchestrator"
DEFAULT_ORCHESTRATOR_REPLAN_STEPS = 6
FLASH_FAMILIES = ("deepseek", "glm", "gemini", "qwen", "hunyuan")
FALLBACK_LITE_MODEL = "thanhnhan9023/gemini-3.7-flash-high"
FALLBACK_PRO_MODEL = "thanhnhan9023/gemini-4-neon"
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
    "rate_limit_waits": 0,
    "sse_comments_filtered": 0,
    "total_cost_vnd": 0.0,
    "cached_tokens_total": 0,
    "prompt_tokens_total": 0,
    "output_tokens_total": 0,
    "by_model": {},
    "alias_routes": {},
    "failover_routes": {},
    "orchestrator_routes": {},
    "last_error": "",
    "recent_errors": [],
}
CATALOG_CACHE_LOCK = threading.Lock()
CATALOG_CACHE = {
    "mtime": -1.0,
    "lite": FALLBACK_LITE_MODEL,
    "flash": FALLBACK_LITE_MODEL,
    "pro": FALLBACK_PRO_MODEL,
    "selected_models": [],
    "per_request_models": [],
    "active_deals": [],
}
COOLDOWN_LOCK = threading.Lock()
MODEL_COOLDOWNS = {}
PACING_LOCK = threading.Lock()
MODEL_LAST_REQUEST = {}
def parse_bool_flag(raw_value, default_value):
    text = str(raw_value or "").strip().lower()
    if not text:
        return default_value
    if text in ("0", "false", "no", "off"):
        return False
    if text in ("1", "true", "yes", "on"):
        return True
    return default_value
def parse_clamped_int(raw_value, default_value, min_value, max_value):
    try:
        parsed = int(str(raw_value or "").strip())
    except ValueError:
        return default_value
    return min(max(parsed, min_value), max_value)
def parse_model_list(raw_value):
    result = []
    for token in str(raw_value or "").split(","):
        cleaned = token.strip()
        if cleaned and cleaned not in result:
            result.append(cleaned)
    return result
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
def resolve_setting(name, file_values, default_value=""):
    env_value = os.environ.get(name, "").strip()
    if env_value:
        return env_value
    file_value = file_values.get(name, "").strip()
    if file_value:
        return file_value
    return default_value
def resolve_config():
    file_values = load_env_file(DEFAULT_ENV_PATH)
    api_key = resolve_setting("CKEY_API_KEY", file_values)
    upstream = resolve_setting("CKEY_UPSTREAM_BASE", file_values, DEFAULT_UPSTREAM_BASE)
    host = resolve_setting("AGY_CKEY_PROXY_HOST", file_values, DEFAULT_HOST)
    port = parse_clamped_int(resolve_setting("AGY_CKEY_PROXY_PORT", file_values, str(DEFAULT_PORT)), DEFAULT_PORT, 1024, 65535)
    upstream_timeout = parse_clamped_int(resolve_setting("AGY_CKEY_UPSTREAM_TIMEOUT", file_values, str(DEFAULT_UPSTREAM_TIMEOUT)), DEFAULT_UPSTREAM_TIMEOUT, 30, 900)
    failover_enabled = parse_bool_flag(resolve_setting("AGY_CKEY_FAILOVER", file_values, "1"), True)
    cooldown_seconds = parse_clamped_int(resolve_setting("AGY_CKEY_COOLDOWN_SECONDS", file_values, str(DEFAULT_COOLDOWN_SECONDS)), DEFAULT_COOLDOWN_SECONDS, 5, 300)
    max_retry_wait = parse_clamped_int(resolve_setting("AGY_CKEY_MAX_RETRY_WAIT", file_values, str(DEFAULT_MAX_RETRY_WAIT)), DEFAULT_MAX_RETRY_WAIT, 5, 120)
    min_interval_ms = parse_clamped_int(resolve_setting("AGY_CKEY_MIN_INTERVAL_MS", file_values, str(DEFAULT_MIN_INTERVAL_MS)), DEFAULT_MIN_INTERVAL_MS, 0, 10000)
    fallback_models = parse_model_list(resolve_setting("AGY_CKEY_FALLBACK_MODELS", file_values))
    lite_model = resolve_setting("AGY_CKEY_LITE_MODEL", file_values)
    flash_model = resolve_setting("AGY_CKEY_FLASH_MODEL", file_values)
    pro_model = resolve_setting("AGY_CKEY_PRO_MODEL", file_values)
    orchestrator_planner = resolve_setting("AGY_CKEY_ORCHESTRATOR_PLANNER", file_values)
    orchestrator_executor = resolve_setting("AGY_CKEY_ORCHESTRATOR_EXECUTOR", file_values)
    orchestrator_replan_steps = parse_clamped_int(resolve_setting("AGY_CKEY_ORCHESTRATOR_REPLAN_STEPS", file_values, str(DEFAULT_ORCHESTRATOR_REPLAN_STEPS)), DEFAULT_ORCHESTRATOR_REPLAN_STEPS, 2, 30)
    return {
        "api_key": api_key,
        "upstream_base": upstream.rstrip("/"),
        "host": host,
        "port": port,
        "upstream_timeout": upstream_timeout,
        "failover_enabled": failover_enabled,
        "cooldown_seconds": cooldown_seconds,
        "max_retry_wait": max_retry_wait,
        "min_interval_ms": min_interval_ms,
        "fallback_models": fallback_models,
        "lite_model": lite_model,
        "flash_model": flash_model,
        "pro_model": pro_model,
        "orchestrator_planner": orchestrator_planner,
        "orchestrator_executor": orchestrator_executor,
        "orchestrator_replan_steps": orchestrator_replan_steps,
    }
def load_catalog_snapshot():
    with CATALOG_CACHE_LOCK:
        try:
            mtime = os.path.getmtime(DEFAULT_CACHE_PATH)
        except OSError:
            return dict(CATALOG_CACHE)
        if mtime == CATALOG_CACHE["mtime"]:
            return dict(CATALOG_CACHE)
        flash_candidate = ""
        pro_candidate = ""
        selected_models = []
        per_request_models = []
        active_deals = []
        try:
            with open(DEFAULT_CACHE_PATH, "r", encoding="utf-8") as handle:
                cache = json.load(handle)
            selected_models = cache.get("selected_models", []) or []
            per_request_models = cache.get("per_request_models", []) or []
            active_deals = cache.get("active_deals", []) or []
            for item in per_request_models:
                model_id = str(item.get("id") or "").strip()
                if model_id:
                    flash_candidate = model_id
                    break
            if not flash_candidate and selected_models:
                flash_candidate = str(selected_models[0].get("id") or "").strip()
            for item in selected_models:
                model_id = str(item.get("id") or "").strip()
                family = str(item.get("family") or "").strip().lower()
                if model_id and family == "claude":
                    pro_candidate = model_id
                    break
            if not pro_candidate and selected_models:
                tier_order = (("neon", 0), ("carbon", 1), ("argon", 2), ("hydrogen", 3), ("helium", 4), ("pro", 5))
                eligible_pro = []
                for item in selected_models:
                    model_id = str(item.get("id") or "").strip()
                    if not model_id:
                        continue
                    per_req = item.get("per_request_price")
                    pricing = item.get("pricing", {}) or {}
                    input_price = pricing.get("input")
                    if per_req is not None and float(per_req) > 100.0:
                        continue
                    if per_req is None and input_price is not None and float(input_price) > 5000.0:
                        continue
                    lowered = model_id.lower()
                    tier_rank = 6
                    for token, rank in tier_order:
                        if token in lowered:
                            tier_rank = rank
                            break
                    eligible_pro.append((tier_rank, float(input_price or 0.0), float(pricing.get("output") or 0.0), model_id))
                if eligible_pro:
                    eligible_pro.sort()
                    pro_candidate = eligible_pro[0][3]
            if not pro_candidate and selected_models:
                pro_candidate = str(selected_models[0].get("id") or "").strip()
        except Exception:
            pass
        CATALOG_CACHE["mtime"] = mtime
        CATALOG_CACHE["lite"] = flash_candidate or FALLBACK_LITE_MODEL
        CATALOG_CACHE["flash"] = flash_candidate or FALLBACK_LITE_MODEL
        CATALOG_CACHE["pro"] = pro_candidate or FALLBACK_PRO_MODEL
        CATALOG_CACHE["selected_models"] = selected_models
        CATALOG_CACHE["per_request_models"] = per_request_models
        CATALOG_CACHE["active_deals"] = active_deals
        return dict(CATALOG_CACHE)
def resolve_alias_for_tier(tier, server):
    if tier == "lite":
        explicit = server.lite_model or server.flash_model
    elif tier == "flash":
        explicit = server.flash_model or server.lite_model
    else:
        explicit = server.pro_model
    if explicit:
        return explicit
    return load_catalog_snapshot().get(tier, FALLBACK_PRO_MODEL if tier == "pro" else FALLBACK_LITE_MODEL)
def resolve_orchestrator_models(server):
    snapshot = load_catalog_snapshot()
    planner = server.orchestrator_planner or server.pro_model or snapshot.get("pro") or FALLBACK_PRO_MODEL
    executor = server.orchestrator_executor or server.flash_model or snapshot.get("flash") or FALLBACK_LITE_MODEL
    return planner, executor
def has_function_response_part(content_item):
    if not isinstance(content_item, dict):
        return False
    parts = content_item.get("parts")
    if not isinstance(parts, list):
        return False
    return any(isinstance(part, dict) and "functionResponse" in part for part in parts)
def content_has_tool_error(content_item):
    if not isinstance(content_item, dict):
        return False
    parts = content_item.get("parts")
    if not isinstance(parts, list):
        return False
    for part in parts:
        if not isinstance(part, dict) or "functionResponse" not in part:
            continue
        func_resp = part.get("functionResponse")
        if not isinstance(func_resp, dict):
            continue
        resp_body = func_resp.get("response")
        if isinstance(resp_body, dict):
            if resp_body.get("error") or resp_body.get("isError") or resp_body.get("is_error"):
                return True
            exit_code = resp_body.get("exitCode", resp_body.get("exit_code"))
            if isinstance(exit_code, int) and exit_code != 0:
                return True
            resp_text = json.dumps(resp_body, ensure_ascii=False).lower()
        else:
            resp_text = str(resp_body or "").lower()
        if any(token in resp_text for token in ("traceback", "syntaxerror", "fatal:", "command exited with code", "permission denied", "error:")):
            return True
    return False
def payload_has_multimodal_media(payload):
    contents = payload.get("contents")
    if not isinstance(contents, list):
        return False
    for item in contents:
        if not isinstance(item, dict):
            continue
        parts = item.get("parts")
        if not isinstance(parts, list):
            continue
        for part in parts:
            if isinstance(part, dict) and ("inlineData" in part or "fileData" in part):
                return True
    return False
def classify_orchestrator_phase(payload, replan_steps):
    if not isinstance(payload, dict):
        return "planner"
    contents = payload.get("contents")
    if not isinstance(contents, list) or not contents:
        return "planner"
    if payload_has_multimodal_media(payload):
        return "planner"
    last_item = contents[-1]
    if not has_function_response_part(last_item):
        return "planner"
    consecutive_tool_turns = 0
    consecutive_tool_errors = 0
    counting_errors = True
    for item in reversed(contents):
        if has_function_response_part(item):
            consecutive_tool_turns += 1
            if counting_errors:
                if content_has_tool_error(item):
                    consecutive_tool_errors += 1
                else:
                    counting_errors = False
            continue
        if isinstance(item, dict) and item.get("role") == "model":
            continue
        break
    if consecutive_tool_errors >= 2:
        return "planner"
    if replan_steps > 0 and consecutive_tool_turns > 0 and (consecutive_tool_turns % replan_steps == 0):
        return "planner"
    return "executor"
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
def resolve_request_route(clean_path, payload, server):
    match = re.match(r"^(/v1beta/models/)([^:?]+)(.*)$", clean_path)
    if not match:
        return clean_path, "", "", ""
    prefix, raw_model, suffix = match.groups()
    if raw_model == VIRTUAL_ORCHESTRATOR_MODEL:
        planner_model, executor_model = resolve_orchestrator_models(server)
        phase = classify_orchestrator_phase(payload, server.orchestrator_replan_steps)
        target_model = planner_model if phase == "planner" else executor_model
        return f"{prefix}{target_model}{suffix}", target_model, raw_model, phase
    if "/" in raw_model:
        return clean_path, raw_model, "", ""
    lowered = raw_model.lower()
    if "lite" in lowered:
        tier = "lite"
    elif "flash" in lowered:
        tier = "flash"
    else:
        tier = "pro"
    resolved_model = resolve_alias_for_tier(tier, server)
    return f"{prefix}{resolved_model}{suffix}", resolved_model, raw_model, ""
def replace_model_in_path(clean_path, new_model):
    match = re.match(r"^(/v1beta/models/)([^:?]+)(.*)$", clean_path)
    if not match:
        return clean_path
    return f"{match.group(1)}{new_model}{match.group(3)}"
def split_model_parts(model_id):
    if "/" in model_id:
        provider_name, base_name = model_id.split("/", 1)
        return provider_name, base_name
    return "", model_id
def infer_family_from_id(model_id):
    lowered = model_id.lower()
    if "hy4" in lowered or "hunyuan" in lowered:
        return "hunyuan"
    for family in ("claude", "deepseek", "gemini", "gpt", "qwen", "glm", "kimi", "grok"):
        if family in lowered:
            return family
    return "other"
def get_pure_per_request_price(item):
    cached_price = item.get("per_request_price")
    if cached_price is not None and float(cached_price) > 0:
        return float(cached_price)
    pricing = item.get("pricing", {}) or {}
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
def is_flash_tier_model(model_id, family):
    lowered = str(model_id or "").lower()
    if family == "gemini":
        return "flash" in lowered or "lite" in lowered
    if family in ("deepseek", "glm", "qwen", "hunyuan"):
        return "pro" not in lowered and "max" not in lowered
    return "flash" in lowered or "lite" in lowered
def is_price_safe_candidate(item, primary_model, primary_family, primary_input_price):
    per_req_price = get_pure_per_request_price(item)
    primary_is_flash = is_flash_tier_model(primary_model, primary_family)
    if per_req_price is not None:
        if primary_is_flash:
            return per_req_price <= 60.0
        return per_req_price <= 100.0
    pricing = item.get("pricing", {}) or {}
    input_price = pricing.get("input")
    if primary_is_flash:
        if input_price is not None and float(input_price) > 0:
            ceiling = max(1500.0, primary_input_price * 2.0) if primary_input_price > 0 else 1500.0
            return float(input_price) <= ceiling
        return True
    if input_price is not None and float(input_price) > 0:
        ceiling = max(4500.0, primary_input_price * 2.0) if primary_input_price > 0 else 4500.0
        return float(input_price) <= ceiling
    return True
def candidate_cost_rank(item):
    per_req_price = get_pure_per_request_price(item)
    if per_req_price is not None:
        return (0, per_req_price, str(item.get("id") or ""))
    pricing = item.get("pricing", {}) or {}
    input_price = pricing.get("input")
    if input_price is not None and float(input_price) > 0:
        return (1, float(input_price), str(item.get("id") or ""))
    return (1, 999999.0, str(item.get("id") or ""))
def build_failover_candidates(primary_model, server):
    if not primary_model:
        return []
    candidates = [primary_model]
    if not server.failover_enabled:
        return candidates
    for configured_model in server.fallback_models:
        if configured_model not in candidates:
            candidates.append(configured_model)
        if len(candidates) >= MAX_FAILOVER_CANDIDATES:
            return candidates
    snapshot = load_catalog_snapshot()
    selected_ids = {str(entry.get("id") or "").strip() for entry in snapshot.get("selected_models", [])}
    per_req_ids = {str(entry.get("id") or "").strip() for entry in snapshot.get("per_request_models", [])}
    pool_by_id = {}
    for entry in snapshot.get("per_request_models", []) + snapshot.get("selected_models", []) + snapshot.get("active_deals", []):
        entry_id = str(entry.get("id") or "").strip()
        if entry_id and entry_id not in pool_by_id:
            pool_by_id[entry_id] = entry
    primary_entry = pool_by_id.get(primary_model, {})
    primary_family = str(primary_entry.get("family") or infer_family_from_id(primary_model)).lower()
    primary_pricing = primary_entry.get("pricing", {}) or {}
    primary_input_price = float(primary_pricing.get("input") or 0.0)
    primary_is_per_req = get_pure_per_request_price(primary_entry) is not None
    primary_provider, primary_base = split_model_parts(primary_model)
    per_req_same_base = []
    per_req_same_family = []
    per_req_other_flash = []
    token_same_base = []
    token_same_family = []
    for entry_id, entry in pool_by_id.items():
        if entry_id in candidates:
            continue
        catalog_info = entry.get("catalog", {}) or {}
        if catalog_info and (not catalog_info.get("supports_gemini", True) or not catalog_info.get("supports_tools", True)):
            continue
        if not is_price_safe_candidate(entry, primary_model, primary_family, primary_input_price):
            continue
        _, candidate_base = split_model_parts(entry_id)
        candidate_family = str(entry.get("family") or infer_family_from_id(entry_id)).lower()
        is_pure_req = get_pure_per_request_price(entry) is not None
        if is_pure_req:
            if candidate_base == primary_base:
                per_req_same_base.append(entry)
            elif candidate_family == primary_family and (entry_id in per_req_ids or entry_id in selected_ids):
                per_req_same_family.append(entry)
            elif primary_is_per_req and is_flash_tier_model(primary_model, primary_family) and is_flash_tier_model(entry_id, candidate_family) and entry_id in per_req_ids:
                per_req_other_flash.append(entry)
        else:
            if candidate_base == primary_base:
                token_same_base.append(entry)
            elif candidate_family == primary_family and entry_id in selected_ids:
                token_same_family.append(entry)
    for group in (per_req_same_base, per_req_same_family, per_req_other_flash, token_same_base, token_same_family):
        group.sort(key=candidate_cost_rank)
    used_providers = {primary_provider} if primary_provider else set()
    ordered_groups = (per_req_same_base, per_req_same_family, per_req_other_flash, token_same_base, token_same_family) if primary_is_per_req else (per_req_same_base, token_same_base, per_req_same_family, token_same_family)
    for pass_distinct_provider in (True, False):
        for group in ordered_groups:
            for entry in group:
                entry_id = str(entry.get("id") or "").strip()
                if not entry_id or entry_id in candidates:
                    continue
                provider_name, _ = split_model_parts(entry_id)
                if pass_distinct_provider and provider_name and provider_name in used_providers:
                    continue
                candidates.append(entry_id)
                if provider_name:
                    used_providers.add(provider_name)
                if len(candidates) >= MAX_FAILOVER_CANDIDATES:
                    return candidates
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
def sanitize_error_text(text):
    redacted = re.sub(r"sk-[A-Za-z0-9._-]+", "sk-REDACTED", str(text or ""))
    collapsed = re.sub(r"\s+", " ", redacted).strip()
    return collapsed[:240]
def record_error(model_name, status_code, detail, original_model=""):
    timestamp = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
    message = sanitize_error_text(detail)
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
    print(f"[agy-ckey-proxy] {timestamp} HTTP {status_code} model={model_name} orig={original_model or '-'} msg={message}", file=sys.stderr, flush=True)
def record_failover_event(from_model, to_model, reason):
    timestamp = time.strftime("%Y-%m-%dT%H:%M:%SZ", time.gmtime())
    route_key = f"{from_model} -> {to_model}"
    with STATS_LOCK:
        STATS["failover_routes"][route_key] = STATS["failover_routes"].get(route_key, 0) + 1
    print(f"[agy-ckey-proxy] {timestamp} FAILOVER {route_key} reason={sanitize_error_text(reason)}", file=sys.stderr, flush=True)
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
        if "responseJsonSchema" in generation_config and "responseSchema" not in generation_config:
            generation_config["responseSchema"] = sanitize_json_schema(generation_config.pop("responseJsonSchema"))
        elif "responseSchema" in generation_config:
            generation_config["responseSchema"] = sanitize_json_schema(generation_config["responseSchema"])
    return payload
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
            planner_model, executor_model = resolve_orchestrator_models(self.server)
            self.send_json(200, {
                "status": "ok",
                "upstream": self.server.upstream_base,
                "port": self.server.server_port,
                "upstream_timeout": self.server.upstream_timeout,
                "failover_enabled": self.server.failover_enabled,
                "cooldown_seconds": self.server.cooldown_seconds,
                "max_retry_wait": self.server.max_retry_wait,
                "min_interval_ms": self.server.min_interval_ms,
                "active_cooldowns": get_active_cooldowns(),
                "uptime_seconds": round(time.time() - START_TIME, 2),
                "pid": os.getpid(),
                "aliases": {
                    "lite": resolve_alias_for_tier("lite", self.server),
                    "flash": resolve_alias_for_tier("flash", self.server),
                    "pro": resolve_alias_for_tier("pro", self.server),
                },
                "orchestrator": {
                    "model": VIRTUAL_ORCHESTRATOR_MODEL,
                    "planner": planner_model,
                    "executor": executor_model,
                    "replan_steps": self.server.orchestrator_replan_steps,
                },
            })
            return
        if self.path == "/stats":
            with STATS_LOCK:
                snapshot = json.loads(json.dumps(STATS))
            snapshot["active_cooldowns"] = get_active_cooldowns()
            snapshot["uptime_seconds"] = round(time.time() - START_TIME, 2)
            self.send_json(200, snapshot)
            return
        if self.path.startswith("/v1beta/models"):
            planner_model, executor_model = resolve_orchestrator_models(self.server)
            models_list = [{
                "name": f"models/{VIRTUAL_ORCHESTRATOR_MODEL}",
                "displayName": f"Orchestrator ({planner_model} -> {executor_model})",
                "inputTokenLimit": 128000,
                "outputTokenLimit": 65536,
                "supportedGenerationMethods": ["generateContent", "streamGenerateContent"],
            }]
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
                    pass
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
        try:
            payload = normalize_gemini_payload(json.loads(raw_body.decode("utf-8")))
        except Exception as err:
            with STATS_LOCK:
                STATS["requests_total"] += 1
                STATS["requests_error"] += 1
            record_error("unknown", 400, f"Invalid JSON request: {err}", "")
            self.send_json(400, {"error": {"message": f"Invalid JSON: {err}"}})
            return
        clean_path, model_name, original_model, orchestrator_phase = resolve_request_route(clean_path, payload, self.server)
        if orchestrator_phase:
            payload = sanitize_cross_model_payload(payload)
        with STATS_LOCK:
            STATS["requests_total"] += 1
            if orchestrator_phase:
                orch_key = f"{orchestrator_phase} -> {model_name}"
                STATS["orchestrator_routes"][orch_key] = STATS["orchestrator_routes"].get(orch_key, 0) + 1
            elif original_model:
                route_key = f"{original_model} -> {model_name}"
                STATS["alias_routes"][route_key] = STATS["alias_routes"].get(route_key, 0) + 1
        incoming_key = self.headers.get("x-goog-api-key", "").strip()
        bearer_key = incoming_key if incoming_key.startswith("sk-") else self.server.api_key
        if not bearer_key:
            with STATS_LOCK:
                STATS["requests_error"] += 1
            record_error(model_name or "unknown", 401, "Missing CKEY_API_KEY", original_model)
            self.send_json(401, {"error": {"message": "CKEY_API_KEY is not configured"}})
            return
        is_stream = ":streamGenerateContent" in clean_path
        response, error_code, error_body, served_model = self.forward_with_resilience(clean_path, model_name, bearer_key, payload)
        if response is None:
            with STATS_LOCK:
                STATS["requests_error"] += 1
            record_error(served_model or model_name or "unknown", error_code, error_body.decode("utf-8", "replace"), original_model)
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
                while True:
                    line = response.readline()
                    if not line:
                        break
                    if is_sse_stream:
                        stripped = line.strip()
                        if not stripped:
                            if not pending_event_data:
                                continue
                            pending_event_data = False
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
                    self.wfile.write(f"{len(line):x}\r\n".encode("ascii") + line + b"\r\n")
                    self.wfile.flush()
                if is_sse_stream and pending_event_data:
                    self.wfile.write(b"2\r\n\r\n\r\n")
                    self.wfile.flush()
                self.wfile.write(b"0\r\n\r\n")
                self.wfile.flush()
                if filtered_comments:
                    with STATS_LOCK:
                        STATS["sse_comments_filtered"] += filtered_comments
                if last_usage:
                    record_usage(served_model or model_name, last_usage)
            else:
                body_bytes = response.read()
                try:
                    resp_obj = json.loads(body_bytes.decode("utf-8", "replace"))
                    if isinstance(resp_obj, dict) and "usageMetadata" in resp_obj:
                        record_usage(served_model or model_name, resp_obj["usageMetadata"])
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
    def send_single_attempt(self, upstream_url, model_name, bearer_key, payload):
        pace_model_request(model_name, self.server.min_interval_ms)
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
                "User-Agent": "agy-ckey-proxy/1.2",
            },
        )
        try:
            response = urllib.request.urlopen(request, timeout=self.server.upstream_timeout)
            return response, response.status, b"", False, 0.0
        except urllib.error.HTTPError as err:
            retry_after = parse_retry_after_header(err.headers)
            error_body = err.read()
            if err.code == 400:
                err_text = error_body.decode("utf-8", "replace").lower()
                if any(token in err_text for token in ("thinking", "thinkingconfig", "thinkingbudget", "thought_signature", "thoughtsignature")):
                    stripped_payload = sanitize_cross_model_payload(payload)
                    gen_cfg = stripped_payload.get("generationConfig")
                    removed_thinking = isinstance(gen_cfg, dict) and "thinkingConfig" in gen_cfg
                    if removed_thinking:
                        gen_cfg.pop("thinkingConfig", None)
                    if removed_thinking or stripped_payload != payload:
                        return self.send_single_attempt(upstream_url, model_name, bearer_key, stripped_payload)
            return None, err.code, error_body, err.code in RETRYABLE_STATUS_CODES, retry_after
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
    def forward_with_resilience(self, clean_path, primary_model, bearer_key, payload):
        candidates = build_failover_candidates(primary_model, self.server)
        if not candidates:
            upstream_url = self.server.upstream_base + clean_path
            response, status_code, error_body, _, _ = self.send_single_attempt(upstream_url, "", bearer_key, payload)
            return response, status_code, error_body, primary_model
        ready_candidates = [candidate for candidate in candidates if get_cooldown_remaining(candidate) <= 0.0]
        last_status = 502
        last_body = b""
        last_model = primary_model
        last_retryable = False
        saw_retryable = False
        last_retry_after = 0.0
        primary_was_cooling = primary_model not in ready_candidates
        primary_family = infer_family_from_id(primary_model)
        for candidate in ready_candidates:
            candidate_path = replace_model_in_path(clean_path, candidate) if candidate != primary_model else clean_path
            upstream_url = self.server.upstream_base + candidate_path
            candidate_payload = sanitize_cross_model_payload(payload) if (candidate != primary_model and infer_family_from_id(candidate) != primary_family) else payload
            response, status_code, error_body, retryable, retry_after = self.send_single_attempt(upstream_url, candidate, bearer_key, candidate_payload)
            if response is not None:
                clear_model_cooldown(candidate)
                if candidate != primary_model:
                    reason = "primary_cooldown" if primary_was_cooling else f"http_{last_status}"
                    record_failover_event(primary_model, candidate, reason)
                return response, status_code, b"", candidate
            last_status = status_code
            last_body = error_body
            last_model = candidate
            last_retryable = retryable
            if retryable:
                saw_retryable = True
            last_retry_after = retry_after
            if not retryable:
                if candidate == primary_model:
                    return None, status_code, error_body, candidate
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
                response, status_code, error_body, retryable, retry_after = self.send_single_attempt(upstream_url, candidate, bearer_key, candidate_payload)
                if response is not None:
                    clear_model_cooldown(candidate)
                    if candidate != primary_model:
                        reason = "primary_cooldown" if primary_was_cooling else f"http_{last_status}"
                        record_failover_event(primary_model, candidate, reason)
                    return response, status_code, b"", candidate
                last_status = status_code
                last_body = error_body
                last_model = candidate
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
            return None, last_status, last_body, last_model
        wait_budget = float(self.server.max_retry_wait)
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
            time.sleep(sleep_seconds)
            waited_total += sleep_seconds
            with STATS_LOCK:
                STATS["requests_retried"] += 1
                if last_status == 429 or not ready_candidates:
                    STATS["rate_limit_waits"] += 1
            target_path = replace_model_in_path(clean_path, target_model) if target_model != primary_model else clean_path
            upstream_url = self.server.upstream_base + target_path
            target_payload = sanitize_cross_model_payload(payload) if (target_model != primary_model and infer_family_from_id(target_model) != primary_family) else payload
            response, status_code, error_body, retryable, retry_after = self.send_single_attempt(upstream_url, target_model, bearer_key, target_payload)
            if response is not None:
                clear_model_cooldown(target_model)
                if target_model != primary_model:
                    record_failover_event(primary_model, target_model, "post_wait_failover")
                return response, status_code, b"", target_model
            last_status = status_code
            last_body = error_body
            last_model = target_model
            last_retryable = retryable
            last_retry_after = retry_after
            if not retryable:
                break
            if status_code == 429:
                cooldown_duration = retry_after if retry_after > 0.0 else float(self.server.cooldown_seconds)
                set_model_cooldown(target_model, min(max(1.0, cooldown_duration), 120.0))
        return None, last_status, last_body, last_model
def main():
    config = resolve_config()
    if config["host"] not in ("127.0.0.1", "localhost"):
        print("ERROR: Proxy must bind to loopback only.", file=sys.stderr)
        return 1
    server = ProxyHTTPServer((config["host"], config["port"]), ProxyRequestHandler)
    server.api_key = config["api_key"]
    server.upstream_base = config["upstream_base"]
    server.upstream_timeout = config["upstream_timeout"]
    server.failover_enabled = config["failover_enabled"]
    server.cooldown_seconds = config["cooldown_seconds"]
    server.max_retry_wait = config["max_retry_wait"]
    server.min_interval_ms = config["min_interval_ms"]
    server.fallback_models = config["fallback_models"]
    server.lite_model = config["lite_model"]
    server.flash_model = config["flash_model"]
    server.pro_model = config["pro_model"]
    server.orchestrator_planner = config["orchestrator_planner"]
    server.orchestrator_executor = config["orchestrator_executor"]
    server.orchestrator_replan_steps = config["orchestrator_replan_steps"]
    def handle_signal(signum, frame):
        threading.Thread(target=server.shutdown, daemon=True).start()
    signal.signal(signal.SIGTERM, handle_signal)
    signal.signal(signal.SIGINT, handle_signal)
    print(f"agy-ckey-proxy listening on http://{config['host']}:{config['port']} -> {config['upstream_base']}", flush=True)
    try:
        server.serve_forever()
    finally:
        server.server_close()
    return 0
if __name__ == "__main__":
    sys.exit(main())
