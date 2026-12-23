#!/usr/bin/env python3
import json
import os
import re
import shutil
import subprocess
import sys
PROVIDER_ID_RE = re.compile(r"^[a-z0-9][a-z0-9._-]{0,31}$")
SECRET_KEY_RE = re.compile(r"(?:^|_)(?:API_KEY|KEY|SECRET|TOKEN|PASSWORD)$")
CONFIG_BOOL_KEYS = {"AGY_FAILOVER", "AGY_STRICT_STREAM_TERMINATION"}
CONFIG_CHOICE_KEYS = {
    "AGY_PROXY_HOST": ("127.0.0.1", "localhost"),
    "AGY_PROXY_PROTOCOL": ("auto", "openai", "gemini"),
    "AGY_REASONING_EFFORT": ("", "auto", "off", "none", "minimal", "low", "medium", "high", "xhigh"),
}
CONFIG_INT_BOUNDS = {
    "AGY_PROXY_PORT": (1024, 65535),
    "AGY_MAX_CONTEXT": (64000, 1000000),
    "AGY_MAX_OUTPUT_TOKENS": (1024, 131072),
    "AGY_UPSTREAM_TIMEOUT": (30, 900),
    "AGY_COOLDOWN_SECONDS": (5, 300),
    "AGY_MAX_RETRY_WAIT": (5, 120),
    "AGY_RETRY_DEADLINE_SECONDS": (0, 120),
    "AGY_MIN_INTERVAL_MS": (0, 10000),
    "AGY_SYNC_TTL_SECONDS": (0, 86400),
    "AGY_SYNC_TIMEOUT_SECONDS": (3, 120),
}
CONFIG_ALIAS_MAP = {
    "upstream": "AGY_PROVIDER_UPSTREAM_BASE",
    "upstream_base": "AGY_PROVIDER_UPSTREAM_BASE",
    "host": "AGY_PROXY_HOST",
    "proxy_host": "AGY_PROXY_HOST",
    "port": "AGY_PROXY_PORT",
    "proxy_port": "AGY_PROXY_PORT",
    "protocol": "AGY_PROXY_PROTOCOL",
    "proxy_protocol": "AGY_PROXY_PROTOCOL",
    "max_context": "AGY_MAX_CONTEXT",
    "max_output": "AGY_MAX_OUTPUT_TOKENS",
    "max_output_tokens": "AGY_MAX_OUTPUT_TOKENS",
    "timeout": "AGY_UPSTREAM_TIMEOUT",
    "upstream_timeout": "AGY_UPSTREAM_TIMEOUT",
    "failover": "AGY_FAILOVER",
    "fallback_models": "AGY_FALLBACK_MODELS",
    "cooldown": "AGY_COOLDOWN_SECONDS",
    "cooldown_seconds": "AGY_COOLDOWN_SECONDS",
    "max_retry_wait": "AGY_MAX_RETRY_WAIT",
    "retry_deadline": "AGY_RETRY_DEADLINE_SECONDS",
    "retry_deadline_seconds": "AGY_RETRY_DEADLINE_SECONDS",
    "strict_stream": "AGY_STRICT_STREAM_TERMINATION",
    "strict_stream_termination": "AGY_STRICT_STREAM_TERMINATION",
    "min_interval_ms": "AGY_MIN_INTERVAL_MS",
    "sync_ttl": "AGY_SYNC_TTL_SECONDS",
    "sync_ttl_seconds": "AGY_SYNC_TTL_SECONDS",
    "sync_timeout": "AGY_SYNC_TIMEOUT_SECONDS",
    "sync_timeout_seconds": "AGY_SYNC_TIMEOUT_SECONDS",
    "extra_models": "AGY_EXTRA_MODELS",
    "include_models": "AGY_INCLUDE_MODELS",
    "exclude_models": "AGY_EXCLUDE_MODELS",
    "default_model": "AGY_DEFAULT_MODEL",
    "model": "AGY_DEFAULT_MODEL",
    "reasoning_effort": "AGY_REASONING_EFFORT",
    "tier_lite": "AGY_TIER_LITE_MODEL",
    "tier_lite_model": "AGY_TIER_LITE_MODEL",
    "tier_flash": "AGY_TIER_FLASH_MODEL",
    "tier_flash_model": "AGY_TIER_FLASH_MODEL",
    "tier_pro": "AGY_TIER_PRO_MODEL",
    "tier_pro_model": "AGY_TIER_PRO_MODEL",
}
SYNC_CONFIG_KEYS = {
    "AGY_PROVIDER_UPSTREAM_BASE",
    "AGY_MAX_CONTEXT",
    "AGY_MAX_OUTPUT_TOKENS",
    "AGY_EXTRA_MODELS",
    "AGY_INCLUDE_MODELS",
    "AGY_EXCLUDE_MODELS",
    "AGY_DEFAULT_MODEL",
    "AGY_SYNC_TIMEOUT_SECONDS",
}
PROXY_CONFIG_KEYS = {
    "AGY_PROVIDER_UPSTREAM_BASE",
    "AGY_PROXY_HOST",
    "AGY_PROXY_PORT",
    "AGY_PROXY_PROTOCOL",
    "AGY_UPSTREAM_TIMEOUT",
    "AGY_MAX_OUTPUT_TOKENS",
    "AGY_FAILOVER",
    "AGY_FALLBACK_MODELS",
    "AGY_COOLDOWN_SECONDS",
    "AGY_MAX_RETRY_WAIT",
    "AGY_RETRY_DEADLINE_SECONDS",
    "AGY_STRICT_STREAM_TERMINATION",
    "AGY_MIN_INTERVAL_MS",
    "AGY_REASONING_EFFORT",
    "AGY_TIER_LITE_MODEL",
    "AGY_TIER_FLASH_MODEL",
    "AGY_TIER_PRO_MODEL",
}
BUILTIN_PROVIDERS = {
    "google": {
        "id": "google",
        "label": "google",
        "description": "Google Account (native)",
        "kind": "native",
        "builtin": True,
        "auth_type": "oauth",
        "docs_url": "",
    },
    "vilao": {
        "id": "vilao",
        "label": "vilao",
        "description": "Vilao AI Gateway",
        "kind": "proxy",
        "builtin": True,
        "upstream_base": "https://api.vilao.ai",
        "upstream_protocol": "auto",
        "models_path": "/v1/models",
        "chat_path": "/v1/chat/completions",
        "auth_header": "Authorization",
        "auth_prefix": "Bearer ",
        "key_prefix": "sk-",
        "env_key_var": "VILAO_API_KEY",
        "env_base_var": "VILAO_UPSTREAM_BASE",
        "default_port": 18789,
        "docs_url": "https://vilao.ai/vi/docs/quickstart",
        "extra_headers": {},
        "static_models": [],
    },
}
def get_home_dir():
    return os.path.expanduser("~")
def get_config_root():
    override = os.environ.get("AGY_PROVIDERS_HOME", "").strip()
    if override:
        return override
    return os.path.join(get_home_dir(), ".config", "agy-providers")
def get_providers_dir():
    return os.path.join(get_config_root(), "providers.d")
def get_global_config_path():
    return os.path.join(get_config_root(), "config.json")
def get_provider_state_dir(provider_id):
    return os.path.join(get_config_root(), "state", provider_id)
def get_base_agy_settings_path():
    return os.path.join(get_home_dir(), ".gemini", "antigravity-cli", "settings.json")
def normalize_upstream_root(raw_url, default_base="https://api.vilao.ai"):
    cleaned = str(raw_url or "").strip().rstrip("/")
    if cleaned.endswith("/v1"):
        cleaned = cleaned[:-3].rstrip("/")
    return cleaned or default_base
def validate_provider_id(provider_id):
    return bool(PROVIDER_ID_RE.match(str(provider_id or "").strip()))
def write_text_atomic(path, content, mode=None):
    parent = os.path.dirname(path)
    if parent:
        os.makedirs(parent, exist_ok=True)
    tmp_path = f"{path}.tmp.{os.getpid()}"
    if mode is not None and os.name != "nt":
        fd = os.open(tmp_path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, mode)
        with os.fdopen(fd, "w", encoding="utf-8") as handle:
            handle.write(content)
        os.chmod(tmp_path, mode)
    else:
        with open(tmp_path, "w", encoding="utf-8") as handle:
            handle.write(content)
    os.replace(tmp_path, path)
    if mode is not None and os.name != "nt":
        try:
            os.chmod(path, mode)
        except OSError:
            pass
def write_json_atomic(path, payload, mode=None):
    write_text_atomic(path, json.dumps(payload, indent=2, ensure_ascii=False) + "\n", mode=mode)
def lock_private_path(path, is_dir=False):
    if not os.path.exists(path):
        return
    if os.name != "nt":
        os.chmod(path, 0o700 if is_dir else 0o600)
        return
    try:
        user_id = os.environ.get("USERNAME") or ""
        if not user_id:
            return
        grant = f"{user_id}:(OI)(CI)F" if is_dir else f"{user_id}:F"
        subprocess.run(
            ["icacls", path, "/inheritance:r", "/grant:r", grant],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            check=False,
        )
    except Exception:
        pass
def load_env_file(env_path):
    values = {}
    if not env_path or not os.path.isfile(env_path):
        return values
    with open(env_path, "r", encoding="utf-8") as handle:
        for raw_line in handle:
            line = raw_line.strip().lstrip("\ufeff")
            if not line or line.startswith("#") or "=" not in line:
                continue
            key, value = line.split("=", 1)
            key = key.strip()
            value = value.strip()
            if len(value) >= 2 and value[0] == value[-1] and value[0] in ("'", '"'):
                value = value[1:-1]
            values[key] = value
    return values
def normalize_manifest(raw_manifest, provider_id):
    base = dict(BUILTIN_PROVIDERS.get(provider_id, {}))
    merged = dict(base)
    if isinstance(raw_manifest, dict):
        merged.update(raw_manifest)
    merged["id"] = provider_id
    merged["label"] = str(merged.get("label") or provider_id).strip()
    merged["description"] = str(merged.get("description") or merged["label"]).strip()
    kind = str(merged.get("kind") or "proxy").strip().lower()
    if kind not in ("native", "proxy", "direct_gemini"):
        kind = "proxy"
    merged["kind"] = kind
    merged["builtin"] = bool(provider_id in BUILTIN_PROVIDERS)
    if kind != "native":
        default_up = str(base.get("upstream_base") or "").strip()
        merged["upstream_base"] = normalize_upstream_root(merged.get("upstream_base") or default_up, default_up)
        merged["upstream_protocol"] = str(merged.get("upstream_protocol") or "auto").strip().lower()
        merged["models_path"] = str(merged.get("models_path") if "models_path" in merged else "/v1/models").strip()
        merged["chat_path"] = str(merged.get("chat_path") if "chat_path" in merged else "/v1/chat/completions").strip()
        merged["auth_header"] = str(merged.get("auth_header") or "Authorization").strip()
        if "auth_prefix" in merged:
            merged["auth_prefix"] = str(merged.get("auth_prefix") or "")
        else:
            merged["auth_prefix"] = "Bearer " if merged["auth_header"].lower() == "authorization" else ""
        merged["key_prefix"] = str(merged.get("key_prefix") or "")
        upper_slug = re.sub(r"[^A-Z0-9]+", "_", provider_id.upper()).strip("_")
        merged["env_key_var"] = str(merged.get("env_key_var") or f"AGY_{upper_slug}_API_KEY").strip()
        merged["env_base_var"] = str(merged.get("env_base_var") or f"AGY_{upper_slug}_UPSTREAM_BASE").strip()
        merged["extra_headers"] = merged.get("extra_headers") if isinstance(merged.get("extra_headers"), dict) else {}
        merged["static_models"] = merged.get("static_models") if isinstance(merged.get("static_models"), list) else []
    return merged
def load_all_providers():
    providers = {}
    for builtin_id, builtin_data in BUILTIN_PROVIDERS.items():
        providers[builtin_id] = normalize_manifest(builtin_data, builtin_id)
    providers_dir = get_providers_dir()
    if os.path.isdir(providers_dir):
        for filename in sorted(os.listdir(providers_dir)):
            if not filename.endswith(".json"):
                continue
            provider_id = filename[:-5].strip().lower()
            if not validate_provider_id(provider_id):
                continue
            full_path = os.path.join(providers_dir, filename)
            try:
                with open(full_path, "r", encoding="utf-8") as handle:
                    raw = json.load(handle)
                if isinstance(raw, dict):
                    providers[provider_id] = normalize_manifest(raw, provider_id)
            except Exception:
                continue
    return providers
def get_default_provider_id(providers=None):
    all_providers = providers if providers is not None else load_all_providers()
    env_default = os.environ.get("AGY_DEFAULT_PROVIDER", "").strip().lower()
    if env_default and env_default in all_providers:
        return env_default
    cfg_path = get_global_config_path()
    if os.path.isfile(cfg_path):
        try:
            with open(cfg_path, "r", encoding="utf-8") as handle:
                cfg = json.load(handle)
            configured = str(cfg.get("default_provider") or "").strip().lower()
            if configured and configured in all_providers:
                return configured
        except Exception:
            pass
    return "google"
def set_default_provider_id(provider_id):
    all_providers = load_all_providers()
    normalized = str(provider_id or "").strip().lower()
    if normalized not in all_providers:
        raise ValueError(f"Unknown provider: {provider_id}")
    cfg_path = get_global_config_path()
    cfg = {}
    if os.path.isfile(cfg_path):
        try:
            with open(cfg_path, "r", encoding="utf-8") as handle:
                loaded = json.load(handle)
            if isinstance(loaded, dict):
                cfg = loaded
        except Exception:
            cfg = {}
    cfg["default_provider"] = normalized
    write_json_atomic(cfg_path, cfg)
    return normalized
def ordered_provider_ids(providers=None):
    all_providers = providers if providers is not None else load_all_providers()
    default_id = get_default_provider_id(all_providers)
    ordered = []
    if default_id in all_providers:
        ordered.append(default_id)
    for builtin_id in BUILTIN_PROVIDERS:
        if builtin_id in all_providers and builtin_id not in ordered:
            ordered.append(builtin_id)
    for custom_id in sorted(all_providers.keys()):
        if custom_id not in ordered:
            ordered.append(custom_id)
    return ordered
def allocate_proxy_port(providers=None):
    all_providers = providers if providers is not None else load_all_providers()
    used_ports = set()
    for manifest in all_providers.values():
        port_val = manifest.get("default_port")
        if isinstance(port_val, int) and port_val > 0:
            used_ports.add(port_val)
    candidate = 18789
    while candidate in used_ports and candidate < 19999:
        candidate += 1
    return candidate
def get_provider_paths(provider_id):
    state_dir = get_provider_state_dir(provider_id)
    return {
        "state_dir": state_dir,
        "env_file": os.path.join(state_dir, "env"),
        "settings_file": os.path.join(state_dir, "settings.json"),
        "cache_file": os.path.join(state_dir, "models_cache.json"),
        "report_file": os.path.join(state_dir, "MODELS_SURVEY.md"),
        "sessions_dir": os.path.join(state_dir, "sessions"),
        "pid_file": os.path.join(state_dir, "proxy.pid"),
        "log_file": os.path.join(state_dir, "proxy.log"),
        "autostart_file": os.path.join(state_dir, "proxy.autostart"),
    }
def parse_config_list(raw_value):
    if not raw_value:
        return []
    items = []
    if isinstance(raw_value, list):
        items = raw_value
    else:
        text = str(raw_value).strip()
        if not text:
            return []
        if text.startswith("["):
            try:
                parsed = json.loads(text)
                if isinstance(parsed, list):
                    items = parsed
                else:
                    items = text.split(",")
            except ValueError:
                items = text.split(",")
        else:
            items = text.split(",")
    ordered = []
    seen = set()
    for item in items:
        cleaned = str(item).strip()
        if cleaned and cleaned not in seen:
            seen.add(cleaned)
            ordered.append(cleaned)
    return ordered
def resolve_provider_env(manifest, env_path=None):
    provider_id = manifest["id"]
    paths = get_provider_paths(provider_id)
    effective_env_path = env_path or paths["env_file"]
    file_values = load_env_file(effective_env_path)
    def lookup(keys, default_value=""):
        for key_name in keys:
            if not key_name:
                continue
            env_val = os.environ.get(key_name, "").strip()
            if env_val:
                return env_val
        for key_name in keys:
            if not key_name:
                continue
            file_val = file_values.get(key_name, "").strip()
            if file_val:
                return file_val
        return default_value
    env_key_var = manifest.get("env_key_var", "")
    env_base_var = manifest.get("env_base_var", "")
    api_key = lookup(["AGY_PROVIDER_API_KEY", env_key_var, "API_KEY"])
    if api_key in ("sk-YOUR_API_KEY", "YOUR_API_KEY"):
        api_key = ""
    raw_base = lookup(
        ["AGY_PROVIDER_UPSTREAM_BASE", env_base_var, "UPSTREAM_BASE"],
        manifest.get("upstream_base", ""),
    )
    upstream_base = normalize_upstream_root(raw_base, manifest.get("upstream_base", ""))
    proxy_host = lookup(["AGY_PROXY_HOST"], "127.0.0.1")
    default_port = str(manifest.get("default_port") or 18789)
    proxy_port = lookup(["AGY_PROXY_PORT"], default_port)
    protocol = lookup(["AGY_PROXY_PROTOCOL"], manifest.get("upstream_protocol", "auto")).lower()
    if protocol not in ("auto", "openai", "gemini"):
        protocol = "auto"
    extra_models = lookup(["AGY_EXTRA_MODELS"], "")
    include_models = lookup(["AGY_INCLUDE_MODELS"], "")
    exclude_models = lookup(["AGY_EXCLUDE_MODELS"], "")
    return {
        "api_key": api_key,
        "upstream_base": upstream_base,
        "proxy_host": proxy_host,
        "proxy_port": proxy_port,
        "protocol": protocol,
        "max_context": lookup(["AGY_MAX_CONTEXT"], "256000"),
        "max_output_tokens": lookup(["AGY_MAX_OUTPUT_TOKENS"], "65536"),
        "upstream_timeout": lookup(["AGY_UPSTREAM_TIMEOUT"], "300"),
        "failover": lookup(["AGY_FAILOVER"], "1"),
        "fallback_models": lookup(["AGY_FALLBACK_MODELS"], ""),
        "cooldown_seconds": lookup(["AGY_COOLDOWN_SECONDS"], "60"),
        "max_retry_wait": lookup(["AGY_MAX_RETRY_WAIT"], "45"),
        "retry_deadline_seconds": lookup(["AGY_RETRY_DEADLINE_SECONDS"], "10"),
        "strict_stream_termination": lookup(["AGY_STRICT_STREAM_TERMINATION"], "1"),
        "min_interval_ms": lookup(["AGY_MIN_INTERVAL_MS"], "0"),
        "sync_ttl_seconds": lookup(["AGY_SYNC_TTL_SECONDS"], "300"),
        "sync_timeout_seconds": lookup(["AGY_SYNC_TIMEOUT_SECONDS"], "10"),
        "extra_models": extra_models,
        "include_models": include_models,
        "exclude_models": exclude_models,
        "default_model": lookup(["AGY_DEFAULT_MODEL"], ""),
        "reasoning_effort": lookup(["AGY_REASONING_EFFORT"], "").lower(),
        "tier_lite_model": lookup(["AGY_TIER_LITE_MODEL"], ""),
        "tier_flash_model": lookup(["AGY_TIER_FLASH_MODEL"], ""),
        "tier_pro_model": lookup(["AGY_TIER_PRO_MODEL"], ""),
        "file_values": file_values,
    }
def write_provider_env_values(manifest, values_map, env_path=None):
    provider_id = manifest["id"]
    paths = get_provider_paths(provider_id)
    state_dir = paths["state_dir"]
    effective_env_file = env_path or paths["env_file"]
    lines = []
    for key_name, value_item in values_map.items():
        if not key_name or value_item == "" or value_item is None:
            continue
        text_val = str(value_item)
        if ("'" not in text_val) and (key_name.endswith("_MODELS") or '"' in text_val or text_val.startswith("[")):
            lines.append(f"{key_name}='{text_val}'")
        else:
            escaped = text_val.replace('"', '\\"')
            lines.append(f'{key_name}="{escaped}"')
    os.makedirs(state_dir, exist_ok=True)
    lock_private_path(state_dir, is_dir=True)
    content = "\n".join(lines) + "\n" if lines else ""
    write_text_atomic(effective_env_file, content, mode=0o600)
    lock_private_path(effective_env_file, is_dir=False)
    return effective_env_file
def resolve_config_key_name(manifest, raw_key):
    cleaned = str(raw_key or "").strip()
    if not cleaned:
        raise ValueError("Configuration key cannot be empty.")
    upper_key = cleaned.upper()
    env_key_var = str(manifest.get("env_key_var") or "").upper()
    if upper_key in ("API_KEY", "AGY_PROVIDER_API_KEY", env_key_var) or SECRET_KEY_RE.search(upper_key):
        raise ValueError(f"Use 'agy provider set-key {manifest['id']}' or 'clear-key' to manage '{cleaned}'.")
    lowered = cleaned.lower()
    if lowered in CONFIG_ALIAS_MAP:
        return CONFIG_ALIAS_MAP[lowered]
    env_base_var = str(manifest.get("env_base_var") or "").upper()
    if upper_key == env_base_var and env_base_var:
        return "AGY_PROVIDER_UPSTREAM_BASE"
    allowed_keys = set(CONFIG_ALIAS_MAP.values())
    if upper_key in allowed_keys:
        return upper_key
    valid_hint = ", ".join(sorted(allowed_keys))
    raise ValueError(f"Unknown configuration key '{cleaned}'. Supported keys: {valid_hint}")
def validate_config_entry(manifest, target_key, raw_value):
    text_val = str(raw_value if raw_value is not None else "").strip()
    if any(ord(ch) < 32 or ord(ch) == 127 for ch in text_val):
        raise ValueError(f"Invalid control character in value for {target_key}.")
    if target_key == "AGY_PROVIDER_UPSTREAM_BASE":
        normalized = normalize_upstream_root(text_val, "")
        if not normalized or not re.match(r"^https?://", normalized, re.IGNORECASE):
            raise ValueError(f"Invalid upstream URL for {target_key}: '{text_val}'")
        return normalized
    if target_key in CONFIG_BOOL_KEYS:
        lowered = text_val.lower()
        if lowered not in ("0", "1", "true", "false", "yes", "no", "on", "off"):
            raise ValueError(f"{target_key} must be boolean (0/1/true/false), got '{text_val}'.")
        return "1" if lowered in ("1", "true", "yes", "on") else "0"
    if target_key in CONFIG_CHOICE_KEYS:
        lowered = text_val.lower()
        choices = CONFIG_CHOICE_KEYS[target_key]
        if lowered not in choices:
            raise ValueError(f"{target_key} must be one of {list(choices)}, got '{text_val}'.")
        return lowered
    if target_key in CONFIG_INT_BOUNDS:
        min_val, max_val = CONFIG_INT_BOUNDS[target_key]
        try:
            parsed = int(text_val)
        except ValueError:
            raise ValueError(f"{target_key} must be an integer between {min_val} and {max_val}.")
        if parsed < min_val or parsed > max_val:
            raise ValueError(f"{target_key} must be between {min_val} and {max_val}, got {parsed}.")
        return str(parsed)
    if target_key == "AGY_EXTRA_MODELS" and text_val:
        try:
            parsed_json = json.loads(text_val)
        except ValueError as err:
            raise ValueError(f"AGY_EXTRA_MODELS must be valid JSON: {err}")
        if not isinstance(parsed_json, (list, dict)):
            raise ValueError("AGY_EXTRA_MODELS must be a JSON array of model IDs or objects.")
    return text_val
def update_provider_config(manifest, updates=None, unset_keys=None):
    provider_id = manifest["id"]
    if manifest.get("kind") == "native":
        raise ValueError(f"Provider '{provider_id}' uses native OAuth and has no proxy/model env config.")
    paths = get_provider_paths(provider_id)
    env_file = paths["env_file"]
    preserved = dict(load_env_file(env_file))
    env_base_var = manifest.get("env_base_var") or "UPSTREAM_BASE"
    changed_keys = []
    for raw_key in (unset_keys or []):
        canonical = resolve_config_key_name(manifest, raw_key)
        storage_key = env_base_var if canonical == "AGY_PROVIDER_UPSTREAM_BASE" else canonical
        if canonical == "AGY_PROVIDER_UPSTREAM_BASE":
            preserved.pop("AGY_PROVIDER_UPSTREAM_BASE", None)
            preserved.pop("UPSTREAM_BASE", None)
        if storage_key in preserved or canonical in preserved:
            preserved.pop(storage_key, None)
            preserved.pop(canonical, None)
        changed_keys.append(canonical)
    for raw_key, raw_value in (updates or []):
        canonical = resolve_config_key_name(manifest, raw_key)
        cleaned_val = validate_config_entry(manifest, canonical, raw_value)
        if canonical == "AGY_PROVIDER_UPSTREAM_BASE":
            preserved.pop("AGY_PROVIDER_UPSTREAM_BASE", None)
            preserved.pop("UPSTREAM_BASE", None)
            preserved[env_base_var] = cleaned_val
        elif cleaned_val == "":
            preserved.pop(canonical, None)
        else:
            preserved[canonical] = cleaned_val
        changed_keys.append(canonical)
    written_file = write_provider_env_values(manifest, preserved, env_path=env_file)
    unique_changed = sorted(set(changed_keys))
    needs_sync = any(key in SYNC_CONFIG_KEYS for key in unique_changed)
    needs_proxy_restart = any(key in PROXY_CONFIG_KEYS for key in unique_changed)
    return written_file, unique_changed, needs_sync, needs_proxy_restart
def resolve_provider_config_view(manifest):
    resolved = resolve_provider_env(manifest)
    file_values = resolved.get("file_values") or {}
    env_base_var = manifest.get("env_base_var") or "UPSTREAM_BASE"
    specs = [
        ("AGY_PROVIDER_UPSTREAM_BASE", resolved["upstream_base"], [env_base_var, "UPSTREAM_BASE"]),
        ("AGY_PROXY_HOST", resolved["proxy_host"], []),
        ("AGY_PROXY_PORT", resolved["proxy_port"], []),
        ("AGY_PROXY_PROTOCOL", resolved["protocol"], []),
        ("AGY_MAX_CONTEXT", resolved["max_context"], []),
        ("AGY_MAX_OUTPUT_TOKENS", resolved["max_output_tokens"], []),
        ("AGY_INCLUDE_MODELS", resolved["include_models"], []),
        ("AGY_EXCLUDE_MODELS", resolved["exclude_models"], []),
        ("AGY_EXTRA_MODELS", resolved["extra_models"], []),
        ("AGY_DEFAULT_MODEL", resolved["default_model"], []),
        ("AGY_UPSTREAM_TIMEOUT", resolved["upstream_timeout"], []),
        ("AGY_MIN_INTERVAL_MS", resolved["min_interval_ms"], []),
        ("AGY_FAILOVER", resolved["failover"], []),
        ("AGY_FALLBACK_MODELS", resolved["fallback_models"], []),
        ("AGY_RETRY_DEADLINE_SECONDS", resolved["retry_deadline_seconds"], []),
        ("AGY_MAX_RETRY_WAIT", resolved["max_retry_wait"], []),
        ("AGY_COOLDOWN_SECONDS", resolved["cooldown_seconds"], []),
        ("AGY_STRICT_STREAM_TERMINATION", resolved["strict_stream_termination"], []),
        ("AGY_REASONING_EFFORT", resolved["reasoning_effort"], []),
        ("AGY_TIER_LITE_MODEL", resolved["tier_lite_model"], []),
        ("AGY_TIER_FLASH_MODEL", resolved["tier_flash_model"], []),
        ("AGY_TIER_PRO_MODEL", resolved["tier_pro_model"], []),
        ("AGY_SYNC_TTL_SECONDS", resolved["sync_ttl_seconds"], []),
        ("AGY_SYNC_TIMEOUT_SECONDS", resolved["sync_timeout_seconds"], []),
    ]
    rows = []
    for key_name, effective_val, aliases in specs:
        lookup_keys = [key_name] + aliases
        source = "default"
        for candidate in lookup_keys:
            if candidate and os.environ.get(candidate, "").strip():
                source = "env"
                break
        else:
            for candidate in lookup_keys:
                if candidate and file_values.get(candidate, "").strip():
                    source = "env_file"
                    break
            else:
                if key_name in ("AGY_PROVIDER_UPSTREAM_BASE", "AGY_PROXY_PORT", "AGY_PROXY_PROTOCOL"):
                    source = "manifest"
        rows.append({
            "key": key_name,
            "value": effective_val,
            "source": source,
        })
    return rows, resolved
def save_provider_key(manifest, raw_key, upstream_override=""):
    provider_id = manifest["id"]
    if manifest.get("kind") == "native":
        raise ValueError(f"Provider '{provider_id}' uses native OAuth, not an API key.")
    cleaned_key = re.sub(r"[\r\n]", "", str(raw_key or "")).strip()
    if not cleaned_key or cleaned_key in ("sk-YOUR_API_KEY", "YOUR_API_KEY"):
        raise ValueError("Invalid or empty API key.")
    required_prefix = str(manifest.get("key_prefix") or "")
    if required_prefix and not cleaned_key.startswith(required_prefix):
        raise ValueError(f"API key for '{provider_id}' must start with '{required_prefix}'.")
    if len(cleaned_key) < 8 or any(ch.isspace() or ord(ch) < 32 or ord(ch) == 127 for ch in cleaned_key):
        raise ValueError("API key format is invalid.")
    paths = get_provider_paths(provider_id)
    env_file = paths["env_file"]
    existing = load_env_file(env_file)
    resolved = resolve_provider_env(manifest, env_file)
    upstream_base = normalize_upstream_root(upstream_override or resolved["upstream_base"], manifest.get("upstream_base", ""))
    env_key_var = manifest.get("env_key_var") or "API_KEY"
    env_base_var = manifest.get("env_base_var") or "UPSTREAM_BASE"
    preserved = dict(existing)
    if upstream_override:
        preserved.pop("AGY_PROVIDER_UPSTREAM_BASE", None)
    preserved[env_key_var] = cleaned_key
    preserved[env_base_var] = upstream_base
    preserved.setdefault("AGY_PROXY_HOST", resolved["proxy_host"])
    preserved.setdefault("AGY_PROXY_PORT", resolved["proxy_port"])
    write_provider_env_values(manifest, preserved, env_path=env_file)
    return env_file, len(cleaned_key), upstream_base
def clear_provider_key(manifest):
    provider_id = manifest["id"]
    paths = get_provider_paths(provider_id)
    if os.path.isfile(paths["env_file"]):
        os.remove(paths["env_file"])
        return True
    return False
def add_custom_provider(provider_id, manifest_data):
    normalized_id = str(provider_id or "").strip().lower()
    if not validate_provider_id(normalized_id):
        raise ValueError("Provider id must match ^[a-z0-9][a-z0-9._-]{0,31}$")
    if normalized_id in BUILTIN_PROVIDERS:
        raise ValueError(f"Cannot overwrite built-in provider '{normalized_id}'.")
    providers = load_all_providers()
    manifest_copy = dict(manifest_data)
    if manifest_copy.get("kind", "proxy") == "proxy" and not manifest_copy.get("default_port"):
        existing_port = providers.get(normalized_id, {}).get("default_port")
        manifest_copy["default_port"] = existing_port or allocate_proxy_port(providers)
    normalized = normalize_manifest(manifest_copy, normalized_id)
    target_path = os.path.join(get_providers_dir(), f"{normalized_id}.json")
    write_json_atomic(target_path, normalized)
    return normalized, target_path
def remove_custom_provider(provider_id):
    normalized_id = str(provider_id or "").strip().lower()
    if normalized_id in BUILTIN_PROVIDERS:
        raise ValueError(f"Cannot remove built-in provider '{normalized_id}'.")
    manifest_path = os.path.join(get_providers_dir(), f"{normalized_id}.json")
    if not os.path.isfile(manifest_path):
        raise ValueError(f"Custom provider '{normalized_id}' does not exist.")
    os.remove(manifest_path)
    if get_default_provider_id() == normalized_id:
        set_default_provider_id("google")
    state_dir = get_provider_state_dir(normalized_id)
    if os.path.isdir(state_dir):
        shutil.rmtree(state_dir, ignore_errors=True)
    return manifest_path
