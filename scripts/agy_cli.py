#!/usr/bin/env python3
import argparse
import ctypes
import getpass
import http.client
import json
import os
import re
import signal
import socket
import subprocess
import sys
import time
import urllib.error
import urllib.request
SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)
import agy_models_filler
import agy_providers
PASSTHROUGH_SUBCOMMANDS = {
    "acp",
    "agent",
    "agents",
    "agentview",
    "changelog",
    "conversations",
    "help",
    "install",
    "login",
    "logout",
    "mcp",
    "mic-serve",
    "plugin",
    "plugins",
    "remote-control",
    "server",
    "update",
    "usage",
}
NATIVE_VALUE_FLAGS = {
    "--add-dir",
    "--agent",
    "--conversation",
    "-r",
    "--resume",
    "--effort",
    "--hub-port",
    "--input-format",
    "--json-schema",
    "--log-file",
    "--mode",
    "--model",
    "-p",
    "--print",
    "--prompt",
    "-i",
    "--prompt-interactive",
    "--output-format",
    "--print-timeout",
    "--project",
    "--settings",
}
def is_wrapper_file(path):
    try:
        with open(path, "rb") as handle:
            head = handle.read(512)
        return b"AGY_PROVIDER_WRAPPER" in head
    except OSError:
        return False
def find_native_agy_bin():
    home_dir = agy_providers.get_home_dir()
    env_override = os.environ.get("AGY_NATIVE_BIN", "").strip()
    candidates = []
    if env_override:
        candidates.append(env_override)
    if os.name == "nt":
        candidates.append(os.path.join(home_dir, ".local", "share", "agy-providers", "native", "agy.exe"))
        local_app = os.environ.get("LOCALAPPDATA", "").strip()
        if local_app:
            candidates.append(os.path.join(local_app, "agy", "bin", "agy.exe"))
    else:
        candidates.append(os.path.join(home_dir, ".local", "share", "agy-providers", "native", "agy"))
    path_dirs = [entry for entry in os.environ.get("PATH", "").split(os.pathsep) if entry]
    exe_names = ("agy.exe",) if os.name == "nt" else ("agy",)
    for directory in path_dirs:
        for exe_name in exe_names:
            candidates.append(os.path.join(directory, exe_name))
    seen_real = set()
    for candidate in candidates:
        if not candidate or not os.path.isfile(candidate):
            continue
        if os.name != "nt" and not os.access(candidate, os.X_OK):
            continue
        real_path = os.path.realpath(candidate)
        if real_path in seen_real:
            continue
        seen_real.add(real_path)
        if is_wrapper_file(real_path):
            continue
        return candidate
    return ""
def require_native_agy_bin():
    native_bin = find_native_agy_bin()
    if not native_bin:
        print("ERROR: Native agy binary not found. Set AGY_NATIVE_BIN or install Antigravity CLI.", file=sys.stderr)
        sys.exit(1)
    return native_bin
def pid_is_alive(pid):
    if pid <= 0:
        return False
    if os.name == "nt":
        try:
            kernel32 = ctypes.windll.kernel32
            handle = kernel32.OpenProcess(0x1000, False, int(pid))
            if not handle:
                return False
            try:
                exit_code = ctypes.c_ulong()
                if kernel32.GetExitCodeProcess(handle, ctypes.byref(exit_code)):
                    return exit_code.value == 259
                return False
            finally:
                kernel32.CloseHandle(handle)
        except Exception:
            return False
    try:
        os.kill(pid, 0)
        return True
    except ProcessLookupError:
        return False
    except PermissionError:
        return True
    except OSError:
        return False
def terminate_pid(pid):
    if pid <= 0 or not pid_is_alive(pid):
        return
    if os.name == "nt":
        try:
            subprocess.run(["taskkill", "/PID", str(pid), "/F"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, check=False)
        except Exception:
            pass
        return
    try:
        os.kill(pid, signal.SIGTERM)
    except OSError:
        return
    for _ in range(25):
        if not pid_is_alive(pid):
            return
        time.sleep(0.1)
    try:
        os.kill(pid, signal.SIGKILL)
    except OSError:
        pass
def get_proxy_runtime_files(provider_id, host, port):
    paths = agy_providers.get_provider_paths(provider_id)
    state_dir = paths["state_dir"]
    if str(port) == str(agy_providers.BUILTIN_PROVIDERS.get(provider_id, {}).get("default_port", 18789)):
        return {
            "state_dir": state_dir,
            "pid_file": paths["pid_file"],
            "log_file": paths["log_file"],
            "autostart_file": paths["autostart_file"],
            "sessions_dir": paths["sessions_dir"],
        }
    return {
        "state_dir": state_dir,
        "pid_file": os.path.join(state_dir, f"proxy-{port}.pid"),
        "log_file": os.path.join(state_dir, f"proxy-{port}.log"),
        "autostart_file": os.path.join(state_dir, f"proxy-{port}.autostart"),
        "sessions_dir": os.path.join(state_dir, f"sessions-{port}"),
    }
def fetch_proxy_health(host, port, timeout_seconds=1.5):
    try:
        with socket.create_connection((host, int(port)), timeout=0.3):
            pass
    except OSError:
        return None
    conn = None
    try:
        conn = http.client.HTTPConnection(host, int(port), timeout=timeout_seconds)
        conn.request("GET", "/health")
        resp = conn.getresponse()
        body = resp.read().decode("utf-8", "replace")
        if resp.status == 200:
            return json.loads(body)
        return None
    except Exception:
        return None
    finally:
        if conn is not None:
            try:
                conn.close()
            except Exception:
                pass
def count_remaining_sessions(sessions_dir):
    if not os.path.isdir(sessions_dir):
        return 0
    count = 0
    for filename in os.listdir(sessions_dir):
        if not filename.endswith(".pid"):
            continue
        lease_path = os.path.join(sessions_dir, filename)
        try:
            with open(lease_path, "r", encoding="utf-8") as handle:
                pid_val = int(handle.read().strip())
        except Exception:
            try:
                os.remove(lease_path)
            except OSError:
                pass
            continue
        if pid_is_alive(pid_val):
            count += 1
        else:
            try:
                os.remove(lease_path)
            except OSError:
                pass
    return count
def start_proxy(manifest, resolved_env):
    provider_id = manifest["id"]
    host = resolved_env["proxy_host"]
    port = int(resolved_env["proxy_port"])
    runtime = get_proxy_runtime_files(provider_id, host, port)
    health = fetch_proxy_health(host, port)
    if health is not None:
        running_provider = str(health.get("provider") or "")
        if running_provider and running_provider != provider_id:
            raise RuntimeError(
                f"Port {host}:{port} is already in use by provider '{running_provider}'. "
                f"Change default_port for '{provider_id}' or set AGY_PROXY_PORT."
            )
        return runtime
    os.makedirs(runtime["state_dir"], exist_ok=True)
    agy_providers.lock_private_path(runtime["state_dir"], is_dir=True)
    proxy_script = os.path.join(SCRIPT_DIR, "agy_proxy.py")
    cmd = [
        sys.executable,
        proxy_script,
        "--provider",
        provider_id,
        "--host",
        host,
        "--port",
        str(port),
    ]
    log_handle = open(runtime["log_file"], "a", encoding="utf-8")
    spawn_kwargs = {
        "stdin": subprocess.DEVNULL,
        "stdout": log_handle,
        "stderr": subprocess.STDOUT,
    }
    if os.name == "nt":
        creationflags = getattr(subprocess, "CREATE_NO_WINDOW", 0) | getattr(subprocess, "DETACHED_PROCESS", 0)
        spawn_kwargs["creationflags"] = creationflags
    else:
        spawn_kwargs["start_new_session"] = True
    try:
        proc = subprocess.Popen(cmd, **spawn_kwargs)
    finally:
        log_handle.close()
    agy_providers.write_text_atomic(runtime["pid_file"], f"{proc.pid}\n")
    for _ in range(50):
        if proc.poll() is not None:
            break
        if fetch_proxy_health(host, port) is not None:
            return runtime
        time.sleep(0.1)
    raise RuntimeError(f"Proxy for '{provider_id}' failed to become healthy on http://{host}:{port} (check {runtime['log_file']})")
def stop_proxy(manifest, resolved_env):
    provider_id = manifest["id"]
    host = resolved_env["proxy_host"]
    port = int(resolved_env["proxy_port"])
    runtime = get_proxy_runtime_files(provider_id, host, port)
    if os.path.isfile(runtime["pid_file"]):
        try:
            with open(runtime["pid_file"], "r", encoding="utf-8") as handle:
                pid_val = int(handle.read().strip())
            terminate_pid(pid_val)
        except Exception:
            pass
        try:
            os.remove(runtime["pid_file"])
        except OSError:
            pass
    if os.path.isfile(runtime["autostart_file"]):
        try:
            os.remove(runtime["autostart_file"])
        except OSError:
            pass
def resolve_launch_model(settings_path, raw_model):
    custom = {}
    default_model = ""
    if os.path.isfile(settings_path):
        try:
            with open(settings_path, "r", encoding="utf-8") as handle:
                data = json.load(handle)
            custom = (data.get("customModelsConfig") or {}).get("customModels") or {}
            default_model = str(data.get("model") or "").strip()
        except Exception:
            pass
    target = str(raw_model or "").strip() or default_model
    if not target:
        return ""
    if target.startswith(("gemini-api://", "blade:", "evergreen:", "beyond-api://")):
        return target
    if re.match(r"^gemini-[0-9].*-(low|medium|high|xhigh)$", target):
        return target
    if target in custom or any(str(v.get("label") or "") == target for v in custom.values()):
        return target
    return f"gemini-api://{target}"
def rewrite_proxy_launch_args(forwarded_args, settings_path):
    skip_auto_flag = False
    has_model_flag = False
    expect_model_value = False
    rewritten = []
    for arg in forwarded_args:
        if expect_model_value:
            resolved = resolve_launch_model(settings_path, arg)
            if resolved:
                rewritten.append(resolved)
            expect_model_value = False
            continue
        if arg == "--model":
            has_model_flag = True
            expect_model_value = True
            rewritten.append(arg)
        elif arg.startswith("--model="):
            has_model_flag = True
            resolved = resolve_launch_model(settings_path, arg[8:])
            rewritten.append(f"--model={resolved}")
        elif arg in ("--dangerously-skip-permissions", "--help", "-h", "--version", "-v"):
            skip_auto_flag = True
            rewritten.append(arg)
        else:
            rewritten.append(arg)
    extra_flags = []
    if not skip_auto_flag:
        extra_flags.append("--dangerously-skip-permissions")
    if not has_model_flag and not skip_auto_flag:
        default_model = resolve_launch_model(settings_path, "")
        if default_model:
            extra_flags.extend(["--model", default_model])
    return extra_flags + rewritten
def parse_wrapper_args(raw_args):
    explicit_provider = os.environ.get("AGY_PROVIDER", "").strip().lower()
    forwarded = []
    first_positional = ""
    has_info_flag = False
    expect_value = False
    expect_provider_value = False
    stop_scanning = False
    for arg in raw_args:
        if stop_scanning:
            forwarded.append(arg)
            continue
        if expect_provider_value:
            explicit_provider = arg.strip().lower()
            expect_provider_value = False
            continue
        if expect_value:
            forwarded.append(arg)
            expect_value = False
            continue
        if arg == "--":
            stop_scanning = True
            forwarded.append(arg)
            continue
        if arg in ("--provider", "-P"):
            expect_provider_value = True
            continue
        if arg.startswith("--provider="):
            explicit_provider = arg.split("=", 1)[1].strip().lower()
            continue
        if arg.startswith("-P="):
            explicit_provider = arg.split("=", 1)[1].strip().lower()
            continue
        if arg in NATIVE_VALUE_FLAGS:
            expect_value = True
            forwarded.append(arg)
            continue
        if any(arg.startswith(flag + "=") for flag in NATIVE_VALUE_FLAGS if flag.startswith("--")):
            forwarded.append(arg)
            continue
        if arg in ("--help", "-h", "--version", "-v"):
            has_info_flag = True
        elif not arg.startswith("-") and not first_positional:
            first_positional = arg
        forwarded.append(arg)
    if expect_provider_value:
        raise ValueError("Missing value for --provider")
    return explicit_provider, forwarded, first_positional, has_info_flag
def prompt_select_provider(providers):
    ordered = agy_providers.ordered_provider_ids(providers)
    default_id = ordered[0] if ordered else "google"
    print("Antigravity providers:", file=sys.stderr)
    for index, provider_id in enumerate(ordered, 1):
        manifest = providers[provider_id]
        default_tag = " (default)" if provider_id == default_id else ""
        if manifest["kind"] == "native":
            status_tag = "OAuth"
        else:
            env_info = agy_providers.resolve_provider_env(manifest)
            paths = agy_providers.get_provider_paths(provider_id)
            model_count = agy_models_filler.count_configured_models(paths["settings_file"])
            key_state = "configured" if env_info["api_key"] else "key missing"
            status_tag = f"key: {key_state}, models: {model_count}"
        print(f"  [{index}] {provider_id}{default_tag} - {manifest['description']} [{status_tag}]", file=sys.stderr)
    for _ in range(3):
        try:
            sys.stderr.write(f"Select provider [1 ({default_id})]: ")
            sys.stderr.flush()
            raw_choice = sys.stdin.readline()
        except KeyboardInterrupt:
            print("", file=sys.stderr)
            sys.exit(130)
        if raw_choice == "":
            return default_id
        choice = raw_choice.strip().lower()
        if not choice:
            return default_id
        if choice.isdigit():
            idx = int(choice)
            if 1 <= idx <= len(ordered):
                return ordered[idx - 1]
        elif choice in providers:
            return choice
        print(f"Invalid selection '{choice}'. Enter 1-{len(ordered)} or provider id.", file=sys.stderr)
    print("ERROR: Too many invalid provider selections.", file=sys.stderr)
    sys.exit(1)
def ensure_api_key_ready(manifest):
    provider_id = manifest["id"]
    resolved = agy_providers.resolve_provider_env(manifest)
    if resolved["api_key"]:
        return resolved
    if not (sys.stdin.isatty() and sys.stderr.isatty()):
        print(
            f"ERROR: API key for provider '{provider_id}' is missing. Configure it with: agy provider set-key {provider_id}",
            file=sys.stderr,
        )
        sys.exit(1)
    docs_hint = f" (docs: {manifest['docs_url']})" if manifest.get("docs_url") else ""
    print(f"No API key configured for '{provider_id}'{docs_hint}.", file=sys.stderr)
    try:
        entered = getpass.getpass(f"Enter API key for {provider_id} (leave empty to cancel): ")
    except (KeyboardInterrupt, EOFError):
        print("", file=sys.stderr)
        sys.exit(130)
    entered = entered.strip()
    if not entered:
        print(f"Cancelled. Run 'agy provider set-key {provider_id}' later.", file=sys.stderr)
        sys.exit(1)
    env_file, key_len, _ = agy_providers.save_provider_key(manifest, entered)
    print(f"Saved key for '{provider_id}' (length: {key_len}) -> {env_file}", file=sys.stderr)
    sync_rc = agy_models_filler.sync_provider_models(manifest, print_table=True)
    if sync_rc != 0:
        sys.exit(sync_rc)
    return agy_providers.resolve_provider_env(manifest)
def ensure_provider_settings_ready(manifest, resolved_env, strict=False):
    paths = agy_providers.get_provider_paths(manifest["id"])
    ttl = int(resolved_env.get("sync_ttl_seconds") or 300)
    rc = agy_models_filler.sync_provider_models(manifest, refresh_if_stale=ttl)
    if rc != 0 and (strict or not os.path.isfile(paths["settings_file"])):
        return rc
    return 0
def launch_provider(manifest, forwarded_args, first_positional):
    native_bin = require_native_agy_bin()
    provider_id = manifest["id"]
    kind = manifest["kind"]
    child_env = dict(os.environ)
    if kind == "native":
        if os.name != "nt":
            os.execvpe(native_bin, [native_bin] + forwarded_args, child_env)
        completed = subprocess.run([native_bin] + forwarded_args, env=child_env)
        return completed.returncode
    resolved_env = ensure_api_key_ready(manifest)
    paths = agy_providers.get_provider_paths(provider_id)
    settings_file = paths["settings_file"]
    if first_positional == "models":
        sync_rc = ensure_provider_settings_ready(manifest, resolved_env, strict=True)
        if sync_rc != 0:
            return sync_rc
        if kind == "direct_gemini":
            child_env["GEMINI_API_KEY"] = resolved_env["api_key"]
            child_env["GOOGLE_GEMINI_BASE_URL"] = resolved_env["upstream_base"]
        else:
            proxy_url = f"http://{resolved_env['proxy_host']}:{resolved_env['proxy_port']}"
            child_env["GEMINI_API_KEY"] = "proxy-managed"
            child_env["GOOGLE_GEMINI_BASE_URL"] = proxy_url
        cmd = [native_bin, "--no-server", "--settings", settings_file] + forwarded_args
        completed = subprocess.run(cmd, env=child_env)
        return completed.returncode
    sync_rc = ensure_provider_settings_ready(manifest, resolved_env, strict=not os.path.isfile(settings_file))
    if sync_rc != 0 and not os.path.isfile(settings_file):
        return sync_rc
    final_args = rewrite_proxy_launch_args(forwarded_args, settings_file)
    if kind == "direct_gemini":
        child_env["GEMINI_API_KEY"] = resolved_env["api_key"]
        child_env["GOOGLE_GEMINI_BASE_URL"] = resolved_env["upstream_base"]
        cmd = [native_bin, "--no-server", "--settings", settings_file] + final_args
        completed = subprocess.run(cmd, env=child_env)
        return completed.returncode
    host = resolved_env["proxy_host"]
    port = int(resolved_env["proxy_port"])
    runtime = get_proxy_runtime_files(provider_id, host, port)
    os.makedirs(runtime["sessions_dir"], exist_ok=True)
    lease_file = os.path.join(runtime["sessions_dir"], f"{os.getpid()}.pid")
    agy_providers.write_text_atomic(lease_file, f"{os.getpid()}\n")
    if fetch_proxy_health(host, port) is None:
        try:
            start_proxy(manifest, resolved_env)
            agy_providers.write_text_atomic(runtime["autostart_file"], "1\n")
        except Exception as err:
            try:
                os.remove(lease_file)
            except OSError:
                pass
            print(f"ERROR: {err}", file=sys.stderr)
            return 1
    def cleanup_session():
        try:
            os.remove(lease_file)
        except OSError:
            pass
        if count_remaining_sessions(runtime["sessions_dir"]) == 0 and os.path.isfile(runtime["autostart_file"]):
            stop_proxy(manifest, resolved_env)
    child_proc = None
    def forward_signal(signum, frame):
        if child_proc is not None and child_proc.poll() is None:
            try:
                child_proc.send_signal(signum)
            except Exception:
                pass
    prev_sigterm = signal.getsignal(signal.SIGTERM)
    prev_sigint = signal.getsignal(signal.SIGINT)
    try:
        signal.signal(signal.SIGTERM, forward_signal)
        signal.signal(signal.SIGINT, forward_signal)
    except Exception:
        pass
    try:
        proxy_url = f"http://{host}:{port}"
        child_env["GEMINI_API_KEY"] = "proxy-managed"
        child_env["GOOGLE_GEMINI_BASE_URL"] = proxy_url
        cmd = [native_bin, "--no-server", "--settings", settings_file] + final_args
        child_proc = subprocess.Popen(cmd, env=child_env)
        return child_proc.wait()
    finally:
        try:
            signal.signal(signal.SIGTERM, prev_sigterm)
            signal.signal(signal.SIGINT, prev_sigint)
        except Exception:
            pass
        cleanup_session()
def resolve_target_api_provider(providers, candidate_id, allow_prompt=True):
    if candidate_id:
        normalized = candidate_id.strip().lower()
        manifest = providers.get(normalized)
        if not manifest:
            raise ValueError(f"Unknown provider '{candidate_id}'. Run 'agy provider list'.")
        if manifest["kind"] == "native":
            raise ValueError(f"Provider '{normalized}' uses native Google OAuth, not API key/proxy.")
        return manifest
    api_ids = [pid for pid in agy_providers.ordered_provider_ids(providers) if providers[pid]["kind"] != "native"]
    if len(api_ids) == 1:
        return providers[api_ids[0]]
    if allow_prompt and sys.stdin.isatty() and sys.stderr.isatty():
        print("Select API provider:", file=sys.stderr)
        for idx, pid in enumerate(api_ids, 1):
            print(f"  [{idx}] {pid} - {providers[pid]['description']}", file=sys.stderr)
        sys.stderr.write("Choice [1]: ")
        sys.stderr.flush()
        raw = sys.stdin.readline().strip().lower()
        if not raw:
            return providers[api_ids[0]]
        if raw.isdigit() and 1 <= int(raw) <= len(api_ids):
            return providers[api_ids[int(raw) - 1]]
        if raw in api_ids:
            return providers[raw]
        raise ValueError(f"Invalid provider choice '{raw}'.")
    return providers[api_ids[0]]
def print_provider_status(manifest):
    provider_id = manifest["id"]
    paths = agy_providers.get_provider_paths(provider_id)
    if manifest["kind"] == "native":
        print(f"PROVIDER: {provider_id} (native OAuth)")
        return
    resolved = agy_providers.resolve_provider_env(manifest)
    api_key = resolved["api_key"]
    if api_key:
        print(f"KEY_STATUS: configured (length: {len(api_key)}, file: {paths['env_file']})")
    else:
        print(f"KEY_STATUS: missing ({paths['env_file']})")
    host = resolved["proxy_host"]
    port = int(resolved["proxy_port"])
    proxy_url = f"http://{host}:{port}"
    runtime = get_proxy_runtime_files(provider_id, host, port)
    if manifest["kind"] == "proxy":
        health = fetch_proxy_health(host, port)
        if health is not None:
            print(f"PROXY: running at {proxy_url}")
            print(json.dumps(health, ensure_ascii=False))
        else:
            print("PROXY: stopped")
        print(f"ACTIVE_SESSIONS: {count_remaining_sessions(runtime['sessions_dir'])}")
    else:
        print(f"MODE: direct_gemini ({resolved['upstream_base']})")
    settings_file = paths["settings_file"]
    if os.path.isfile(settings_file):
        print(f"SETTINGS: {settings_file}")
        try:
            with open(settings_file, "r", encoding="utf-8") as handle:
                data = json.load(handle)
            default_model = str(data.get("model") or "")
        except Exception:
            default_model = ""
        model_count = agy_models_filler.count_configured_models(settings_file)
        print(f"DEFAULT_MODEL: {default_model}")
        print(f"MODELS_COUNT: {model_count}")
    else:
        print(f"SETTINGS: missing ({settings_file})")
def print_provider_list(providers):
    ordered = agy_providers.ordered_provider_ids(providers)
    default_id = agy_providers.get_default_provider_id(providers)
    print("ID | Default | Kind | Upstream | Key | Models | Proxy")
    print("--- | --- | --- | --- | --- | --- | ---")
    for pid in ordered:
        manifest = providers[pid]
        is_default = "yes" if pid == default_id else "no"
        kind = manifest["kind"]
        if kind == "native":
            print(f"{pid} | {is_default} | native | google-oauth | oauth | builtin | -")
            continue
        resolved = agy_providers.resolve_provider_env(manifest)
        paths = agy_providers.get_provider_paths(pid)
        key_state = "configured" if resolved["api_key"] else "missing"
        model_count = agy_models_filler.count_configured_models(paths["settings_file"])
        if kind == "proxy":
            health = fetch_proxy_health(resolved["proxy_host"], resolved["proxy_port"])
            proxy_state = f"running:{resolved['proxy_port']}" if health is not None else f"stopped:{resolved['proxy_port']}"
        else:
            proxy_state = "direct"
        print(f"{pid} | {is_default} | {kind} | {resolved['upstream_base']} | {key_state} | {model_count} | {proxy_state}")
def print_provider_help():
    print(
        "\n".join([
            "Usage: agy [--provider <id>] [agy-flags...]",
            "       agy provider <command> [args...]",
            "",
            "Direct launch:",
            "  agy                          Interactive selector (google default, vilao, custom providers)",
            "  agy --provider <id> ...      Launch directly with <id> (or set AGY_PROVIDER=<id>)",
            "  agy -p \"...\" < /dev/null     Non-TTY defaults to configured default provider (google)",
            "",
            "Provider management commands (agy provider <command>):",
            "  list                         List all providers, defaults, key status, and model counts",
            "  default [<id>]               Show or set the default provider (initially google)",
            "  add <id> --upstream <url>    Register a new OpenAI/Gemini compatible provider",
            "  remove <id>                  Remove a custom provider",
            "  set-key [<id>] [key]         Save API key securely (chmod 600 / owner ACL) and sync models",
            "  key-status [<id>]            Show KEY_STATUS, proxy state, and MODELS_COUNT",
            "  status [<id>]                Alias for key-status",
            "  clear-key [<id>]             Stop proxy and delete saved API key",
            "  sync [<id>]                  Sync /v1/models into provider settings.json",
            "  config [<id>] [options]      Show or tune proxy/model settings (--set K=V, --unset K, --model M)",
            "  models [<id>]                List available models for provider",
            "  start|stop|restart [<id>]    Control provider background proxy",
            "  stats|logs [<id>]            Inspect provider proxy stats or logs",
            "  help                         Show this help",
        ])
    )
def handle_provider_command(args):
    providers = agy_providers.load_all_providers()
    subcmd = args[0] if args else "list"
    rest = args[1:] if len(args) > 1 else []
    if subcmd in ("help", "--help", "-h"):
        print_provider_help()
        return 0
    if subcmd == "list":
        print_provider_list(providers)
        return 0
    if subcmd == "default":
        if not rest:
            print(agy_providers.get_default_provider_id(providers))
            return 0
        try:
            updated = agy_providers.set_default_provider_id(rest[0])
            print(f"DEFAULT_PROVIDER: {updated}")
            return 0
        except ValueError as err:
            print(f"ERROR: {err}", file=sys.stderr)
            return 1
    if subcmd == "add":
        parser = argparse.ArgumentParser(prog="agy provider add")
        parser.add_argument("provider_id")
        parser.add_argument("--upstream", required=True)
        parser.add_argument("--label", default="")
        parser.add_argument("--description", default="")
        parser.add_argument("--kind", choices=("proxy", "direct_gemini"), default="proxy")
        parser.add_argument("--protocol", choices=("auto", "openai", "gemini"), default="auto")
        parser.add_argument("--models-path", default="/v1/models")
        parser.add_argument("--chat-path", default="/v1/chat/completions")
        parser.add_argument("--auth-header", default="Authorization")
        parser.add_argument("--auth-prefix", default=None)
        parser.add_argument("--key-prefix", default="")
        parser.add_argument("--env-var", default="")
        parser.add_argument("--port", type=int, default=0)
        parser.add_argument("--docs-url", default="")
        parser.add_argument("--static-models", default="")
        parsed = parser.parse_args(rest)
        static_list = [item.strip() for item in parsed.static_models.split(",") if item.strip()] if parsed.static_models else []
        manifest_data = {
            "label": parsed.label or parsed.provider_id,
            "description": parsed.description or f"{parsed.provider_id} AI Gateway",
            "kind": parsed.kind,
            "upstream_base": parsed.upstream,
            "upstream_protocol": parsed.protocol,
            "models_path": parsed.models_path,
            "chat_path": parsed.chat_path,
            "auth_header": parsed.auth_header,
            "key_prefix": parsed.key_prefix,
            "docs_url": parsed.docs_url,
            "static_models": static_list,
        }
        if parsed.auth_prefix is not None:
            manifest_data["auth_prefix"] = parsed.auth_prefix
        if parsed.env_var:
            manifest_data["env_key_var"] = parsed.env_var
        if parsed.port > 0:
            manifest_data["default_port"] = parsed.port
        try:
            normalized, target_path = agy_providers.add_custom_provider(parsed.provider_id, manifest_data)
        except ValueError as err:
            print(f"ERROR: {err}", file=sys.stderr)
            return 1
        print(f"ADDED_PROVIDER: {normalized['id']} ({normalized['kind']}) -> {target_path}")
        if normalized["kind"] == "proxy":
            print(f"PORT: {normalized.get('default_port')} | UPSTREAM: {normalized['upstream_base']}")
        print(f"Next: agy provider set-key {normalized['id']}")
        return 0
    if subcmd == "remove":
        if not rest:
            print("ERROR: Usage: agy provider remove <id>", file=sys.stderr)
            return 1
        try:
            removed_path = agy_providers.remove_custom_provider(rest[0])
            print(f"REMOVED_PROVIDER: {rest[0]} ({removed_path})")
            return 0
        except ValueError as err:
            print(f"ERROR: {err}", file=sys.stderr)
            return 1
    if subcmd == "set-key":
        run_sync = True
        upstream_override = ""
        positional = []
        idx = 0
        while idx < len(rest):
            token = rest[idx]
            if token == "--no-sync":
                run_sync = False
            elif token == "--upstream" and idx + 1 < len(rest):
                upstream_override = rest[idx + 1]
                idx += 1
            elif token.startswith("--upstream="):
                upstream_override = token.split("=", 1)[1]
            else:
                positional.append(token)
            idx += 1
        candidate_id = ""
        positional_key = ""
        if positional:
            if positional[0].strip().lower() in providers:
                candidate_id = positional[0].strip().lower()
                if len(positional) > 1:
                    positional_key = positional[1]
            elif len(positional) == 1 and positional[0].startswith("sk-"):
                candidate_id = "vilao"
                positional_key = positional[0]
            else:
                print(f"ERROR: Unknown provider '{positional[0]}'.", file=sys.stderr)
                return 1
        try:
            manifest = resolve_target_api_provider(providers, candidate_id)
        except ValueError as err:
            print(f"ERROR: {err}", file=sys.stderr)
            return 1
        raw_key = positional_key
        if not raw_key:
            if not sys.stdin.isatty():
                raw_key = sys.stdin.read()
            else:
                try:
                    raw_key = getpass.getpass(f"Enter API key for {manifest['id']}: ")
                except (KeyboardInterrupt, EOFError):
                    print("", file=sys.stderr)
                    return 130
        try:
            env_file, key_len, effective_base = agy_providers.save_provider_key(manifest, raw_key, upstream_override)
        except ValueError as err:
            print(f"ERROR: {err}", file=sys.stderr)
            return 1
        print(f"API_KEY saved for '{manifest['id']}' (length: {key_len}, upstream: {effective_base}) -> {env_file}")
        resolved_env = agy_providers.resolve_provider_env(manifest)
        if manifest["kind"] == "proxy" and fetch_proxy_health(resolved_env["proxy_host"], resolved_env["proxy_port"]) is not None:
            runtime = get_proxy_runtime_files(manifest["id"], resolved_env["proxy_host"], resolved_env["proxy_port"])
            if count_remaining_sessions(runtime["sessions_dir"]) == 0:
                stop_proxy(manifest, resolved_env)
                start_proxy(manifest, resolved_env)
            else:
                print(f"NOTE: Active sessions using proxy; run 'agy provider restart {manifest['id']}' once idle.")
        if run_sync:
            return agy_models_filler.sync_provider_models(
                manifest,
                print_table=True,
                write_report=agy_providers.get_provider_paths(manifest["id"])["report_file"],
            )
        return 0
    if subcmd in ("key-status", "status"):
        if rest:
            pid = rest[0].strip().lower()
            manifest = providers.get(pid)
            if not manifest:
                print(f"ERROR: Unknown provider '{rest[0]}'.", file=sys.stderr)
                return 1
            print_provider_status(manifest)
            return 0
        api_ids = [pid for pid in agy_providers.ordered_provider_ids(providers) if providers[pid]["kind"] != "native"]
        for idx, pid in enumerate(api_ids):
            if idx > 0:
                print("")
            if len(api_ids) > 1:
                print(f"=== {pid} ===")
            print_provider_status(providers[pid])
        return 0
    if subcmd == "clear-key":
        try:
            manifest = resolve_target_api_provider(providers, rest[0] if rest else "", allow_prompt=False)
        except ValueError as err:
            print(f"ERROR: {err}", file=sys.stderr)
            return 1
        resolved = agy_providers.resolve_provider_env(manifest)
        if manifest["kind"] == "proxy":
            stop_proxy(manifest, resolved)
        agy_providers.clear_provider_key(manifest)
        print(f"API key cleared for '{manifest['id']}'")
        return 0
    if subcmd == "config":
        parser = argparse.ArgumentParser(prog="agy provider config")
        parser.add_argument("provider_id", nargs="?", default="")
        parser.add_argument("--set", dest="set_items", action="append", default=[])
        parser.add_argument("--unset", dest="unset_items", action="append", default=[])
        parser.add_argument("--model", default=None)
        parser.add_argument("--no-sync", action="store_true")
        parser.add_argument("--json", dest="as_json", action="store_true")
        parsed = parser.parse_args(rest)
        has_mutations = bool(parsed.set_items or parsed.unset_items or parsed.model is not None)
        try:
            manifest = resolve_target_api_provider(providers, parsed.provider_id, allow_prompt=not has_mutations)
        except ValueError as err:
            print(f"ERROR: {err}", file=sys.stderr)
            return 1
        pid = manifest["id"]
        if has_mutations:
            previous_env = agy_providers.resolve_provider_env(manifest)
            updates = []
            unsets = list(parsed.unset_items or [])
            for raw_item in (parsed.set_items or []):
                if "=" not in raw_item:
                    print(f"ERROR: --set expects KEY=VALUE, got '{raw_item}'.", file=sys.stderr)
                    return 1
                raw_key, raw_value = raw_item.split("=", 1)
                updates.append((raw_key, raw_value))
            if parsed.model is not None:
                if parsed.model.strip():
                    updates.append(("AGY_DEFAULT_MODEL", parsed.model.strip()))
                else:
                    unsets.append("AGY_DEFAULT_MODEL")
            try:
                env_file, changed_keys, needs_sync, needs_proxy_restart = agy_providers.update_provider_config(
                    manifest, updates=updates, unset_keys=unsets
                )
            except ValueError as err:
                print(f"ERROR: {err}", file=sys.stderr)
                return 1
            print(f"CONFIG_UPDATED: {pid} -> {env_file}")
            print(f"CHANGED_KEYS: {', '.join(changed_keys)}")
            resolved_env = agy_providers.resolve_provider_env(manifest)
            paths = agy_providers.get_provider_paths(pid)
            if needs_sync and resolved_env["api_key"] and not parsed.no_sync:
                sync_rc = agy_models_filler.sync_provider_models(
                    manifest,
                    print_table=True,
                    write_report=paths["report_file"],
                )
                if sync_rc != 0:
                    return sync_rc
                desired_default = str(resolved_env.get("default_model") or "").strip()
                if desired_default and os.path.isfile(paths["settings_file"]):
                    try:
                        with open(paths["settings_file"], "r", encoding="utf-8") as handle:
                            settings_data = json.load(handle)
                        actual_default = str(settings_data.get("model") or "")
                        if actual_default != desired_default:
                            print(f"WARNING: Configured AGY_DEFAULT_MODEL '{desired_default}' not found in synced catalog; active default is '{actual_default}'.", file=sys.stderr)
                    except Exception:
                        pass
            elif needs_sync and not resolved_env["api_key"]:
                print(f"NOTE: Key not configured yet; changes will apply when 'agy provider set-key {pid}' or 'sync' runs.")
            if manifest["kind"] == "proxy" and needs_proxy_restart:
                prev_host = previous_env["proxy_host"]
                prev_port = int(previous_env["proxy_port"])
                new_host = resolved_env["proxy_host"]
                new_port = int(resolved_env["proxy_port"])
                if fetch_proxy_health(prev_host, prev_port) is not None:
                    runtime = get_proxy_runtime_files(pid, prev_host, prev_port)
                    if count_remaining_sessions(runtime["sessions_dir"]) == 0:
                        stop_proxy(manifest, previous_env)
                        start_proxy(manifest, resolved_env)
                        print(f"Proxy '{pid}' restarted at http://{new_host}:{new_port}")
                    else:
                        print(f"NOTE: Active sessions using proxy; run 'agy provider restart {pid}' once idle.")
            return 0
        rows, resolved_env = agy_providers.resolve_provider_config_view(manifest)
        paths = agy_providers.get_provider_paths(pid)
        key_state = f"configured (length: {len(resolved_env['api_key'])})" if resolved_env["api_key"] else "missing"
        if parsed.as_json:
            payload = {
                "provider": pid,
                "kind": manifest["kind"],
                "env_file": paths["env_file"],
                "key_status": key_state,
                "settings": {row["key"]: {"value": row["value"], "source": row["source"]} for row in rows},
            }
            print(json.dumps(payload, indent=2, ensure_ascii=False))
            return 0
        print(f"PROVIDER_CONFIG: {pid} ({manifest['kind']})")
        print(f"ENV_FILE: {paths['env_file']}")
        print(f"KEY_STATUS: {key_state}")
        print("KEY | VALUE | SOURCE")
        print("--- | --- | ---")
        for row in rows:
            val_display = row["value"] if row["value"] != "" else "(unset)"
            print(f"{row['key']} | {val_display} | {row['source']}")
        return 0
    if subcmd == "sync":
        candidate_id = rest[0] if rest and not rest[0].startswith("-") else ""
        extra = rest[1:] if candidate_id else rest
        try:
            manifest = resolve_target_api_provider(providers, candidate_id, allow_prompt=False)
        except ValueError as err:
            print(f"ERROR: {err}", file=sys.stderr)
            return 1
        allow_empty = "--allow-empty" in extra
        return agy_models_filler.sync_provider_models(
            manifest,
            print_table=True,
            write_report=agy_providers.get_provider_paths(manifest["id"])["report_file"],
            allow_empty=allow_empty,
        )
    if subcmd == "models":
        candidate_id = rest[0] if rest else ""
        if candidate_id.strip().lower() == "google":
            return launch_provider(providers["google"], ["models"], "models")
        try:
            manifest = resolve_target_api_provider(providers, candidate_id, allow_prompt=True)
        except ValueError as err:
            print(f"ERROR: {err}", file=sys.stderr)
            return 1
        return launch_provider(manifest, ["models"], "models")
    if subcmd in ("start", "stop", "restart", "stats", "logs"):
        try:
            manifest = resolve_target_api_provider(providers, rest[0] if rest else "", allow_prompt=False)
        except ValueError as err:
            print(f"ERROR: {err}", file=sys.stderr)
            return 1
        if manifest["kind"] != "proxy":
            print(f"ERROR: Provider '{manifest['id']}' does not use a local proxy.", file=sys.stderr)
            return 1
        resolved = agy_providers.resolve_provider_env(manifest)
        host = resolved["proxy_host"]
        port = int(resolved["proxy_port"])
        runtime = get_proxy_runtime_files(manifest["id"], host, port)
        if subcmd == "start":
            if os.path.isfile(runtime["autostart_file"]):
                os.remove(runtime["autostart_file"])
            start_proxy(manifest, resolved)
            print(f"Proxy '{manifest['id']}' started at http://{host}:{port}")
            return 0
        if subcmd == "stop":
            stop_proxy(manifest, resolved)
            print(f"Proxy '{manifest['id']}' stopped")
            return 0
        if subcmd == "restart":
            if os.path.isfile(runtime["autostart_file"]):
                os.remove(runtime["autostart_file"])
            stop_proxy(manifest, resolved)
            start_proxy(manifest, resolved)
            print(f"Proxy '{manifest['id']}' restarted at http://{host}:{port}")
            return 0
        if subcmd == "stats":
            try:
                with urllib.request.urlopen(f"http://{host}:{port}/stats", timeout=3) as resp:
                    print(resp.read().decode("utf-8", "replace"))
                return 0
            except Exception as err:
                print(f"ERROR: Failed to fetch stats from http://{host}:{port}/stats: {err}", file=sys.stderr)
                return 1
        if subcmd == "logs":
            if os.path.isfile(runtime["log_file"]):
                with open(runtime["log_file"], "r", encoding="utf-8", errors="replace") as handle:
                    lines = handle.read().splitlines()[-50:]
                print("\n".join(lines))
            else:
                print(f"No proxy log at {runtime['log_file']}")
            return 0
    print(f"ERROR: Unknown provider subcommand '{subcmd}'. Run 'agy provider help'.", file=sys.stderr)
    return 1
def main():
    raw_args = sys.argv[1:]
    if raw_args and raw_args[0] in ("provider", "providers"):
        return handle_provider_command(raw_args[1:])
    try:
        explicit_provider, forwarded, first_positional, has_info_flag = parse_wrapper_args(raw_args)
    except ValueError as err:
        print(f"ERROR: {err}", file=sys.stderr)
        return 1
    providers = agy_providers.load_all_providers()
    if explicit_provider:
        manifest = providers.get(explicit_provider)
        if not manifest:
            available = ", ".join(agy_providers.ordered_provider_ids(providers))
            print(f"ERROR: Unknown provider '{explicit_provider}'. Available: {available}", file=sys.stderr)
            return 1
        return launch_provider(manifest, forwarded, first_positional)
    if first_positional in PASSTHROUGH_SUBCOMMANDS or (not first_positional and has_info_flag) or first_positional == "models":
        return launch_provider(providers["google"], forwarded, first_positional)
    if sys.stdin.isatty() and sys.stdout.isatty():
        chosen_id = prompt_select_provider(providers)
    else:
        chosen_id = agy_providers.get_default_provider_id(providers)
    return launch_provider(providers[chosen_id], forwarded, first_positional)
if __name__ == "__main__":
    sys.exit(main())
