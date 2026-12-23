#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_HOME="${TEST_HOME:-${TMPDIR:-/tmp}/ngdtin979-rule-test-home.$$}"
FAILURES=0
fail() {
  echo "FAIL: $1" >&2
  FAILURES=$((FAILURES + 1))
}
pass() {
  echo "PASS: $1"
}
cleanup() {
  rm -rf "${TEST_HOME}"
}
trap cleanup EXIT
rm -rf "${TEST_HOME}"
mkdir -p "${TEST_HOME}/.config"
cp -a "${REPO_ROOT}" "${TEST_HOME}/.config/ngdtin979-rule"
rm -rf "${TEST_HOME}/.config/ngdtin979-rule/.git"
export HOME="${TEST_HOME}"
export PATH="${HOME}/.local/bin:${PATH}"
unset AGY_PROVIDER AGY_DEFAULT_PROVIDER AGY_NATIVE_BIN AGY_WRAPPER_ACTIVE AGY_PROVIDERS_HOME || true
echo "TEST_HOME=${TEST_HOME}"
echo "--- preflight: every source the bootstrap copies must exist ---"
for REQUIRED_FILE in \
  "${REPO_ROOT}/AGENTS.md" \
  "${REPO_ROOT}/ANTIGRAVITY_SETUP.md" \
  "${REPO_ROOT}/AGY_PROVIDERS.md" \
  "${REPO_ROOT}/MEMORY_TEMPLATE.md" \
  "${REPO_ROOT}/skills/agy-provider/SKILL.md" \
  "${REPO_ROOT}/skills/auto-compact/SKILL.md" \
  "${REPO_ROOT}/hooks/hooks.json" \
  "${REPO_ROOT}/hooks/auto_compact_guard.py" \
  "${REPO_ROOT}/scripts/agy" \
  "${REPO_ROOT}/scripts/agy.ps1" \
  "${REPO_ROOT}/scripts/agy.cmd" \
  "${REPO_ROOT}/scripts/agy_cli.py" \
  "${REPO_ROOT}/scripts/agy_providers.py" \
  "${REPO_ROOT}/scripts/agy_proxy.py" \
  "${REPO_ROOT}/scripts/agy_models_filler.py" ; do
  if [ -f "${REQUIRED_FILE}" ]; then
    pass "preflight source exists $(basename "${REQUIRED_FILE}")"
  else
    fail "preflight source missing ${REQUIRED_FILE}"
  fi
done
echo "--- step 2: install root rules, global skills, and auto-compact hook ---"
mkdir -p "${HOME}/.gemini/config/rules" "${HOME}/.gemini/config/skills/agy-provider" "${HOME}/.gemini/config/skills/auto-compact" "${HOME}/.gemini/config/hooks"
cp "${HOME}/.config/ngdtin979-rule/AGENTS.md" "${HOME}/.gemini/AGENTS.md"
cp "${HOME}/.config/ngdtin979-rule/ANTIGRAVITY_SETUP.md" \
   "${HOME}/.config/ngdtin979-rule/AGY_PROVIDERS.md" \
   "${HOME}/.config/ngdtin979-rule/MEMORY_TEMPLATE.md" \
   "${HOME}/.gemini/config/rules/"
cp "${HOME}/.config/ngdtin979-rule/skills/agy-provider/SKILL.md" \
   "${HOME}/.gemini/config/skills/agy-provider/SKILL.md"
cp "${HOME}/.config/ngdtin979-rule/skills/auto-compact/SKILL.md" \
   "${HOME}/.gemini/config/skills/auto-compact/SKILL.md"
cp "${HOME}/.config/ngdtin979-rule/hooks/auto_compact_guard.py" \
   "${HOME}/.gemini/config/hooks/auto_compact_guard.py"
cp "${HOME}/.config/ngdtin979-rule/hooks/hooks.json" \
   "${HOME}/.gemini/config/hooks.json"
for INSTALLED in \
  "${HOME}/.gemini/AGENTS.md" \
  "${HOME}/.gemini/config/rules/ANTIGRAVITY_SETUP.md" \
  "${HOME}/.gemini/config/rules/AGY_PROVIDERS.md" \
  "${HOME}/.gemini/config/rules/MEMORY_TEMPLATE.md" \
  "${HOME}/.gemini/config/skills/agy-provider/SKILL.md" \
  "${HOME}/.gemini/config/skills/auto-compact/SKILL.md" \
  "${HOME}/.gemini/config/hooks/auto_compact_guard.py" \
  "${HOME}/.gemini/config/hooks.json" ; do
  if [ -f "${INSTALLED}" ]; then
    pass "installed ${INSTALLED#${HOME}/}"
  else
    fail "missing ${INSTALLED}"
  fi
done
AGENTS_BYTES=$(wc -c < "${HOME}/.gemini/AGENTS.md")
if [ "${AGENTS_BYTES}" -le 24000 ]; then
  pass "AGENTS.md is ${AGENTS_BYTES} bytes, under the 24000 byte limit"
else
  fail "AGENTS.md is ${AGENTS_BYTES} bytes, over the 24000 byte limit"
fi
MEMORY_BYTES=$(wc -c < "${REPO_ROOT}/MEMORY.md")
if [ "${MEMORY_BYTES}" -le 6000 ]; then
  pass "MEMORY.md is ${MEMORY_BYTES} bytes, under the 6000 byte limit"
else
  fail "MEMORY.md is ${MEMORY_BYTES} bytes, over the 6000 byte limit"
fi
echo "--- step 3: install unified agy toolchain without native agy binary first ---"
install_toolchain() {
  mkdir -p "${HOME}/.local/share/agy-providers/native" "${HOME}/.local/bin"
  for PY_FILE in agy_providers.py agy_models_filler.py agy_proxy.py agy_cli.py; do
    cp "${HOME}/.config/ngdtin979-rule/scripts/${PY_FILE}" "${HOME}/.local/share/agy-providers/${PY_FILE}"
  done
  if [ -e "${HOME}/.local/bin/agy" ] && ! head -c 256 "${HOME}/.local/bin/agy" 2>/dev/null | grep -F "AGY_PROVIDER_WRAPPER" >/dev/null; then
    if [ -L "${HOME}/.local/bin/agy" ]; then
      RESOLVED_AGY=$(python3 -c 'import os, sys; print(os.path.realpath(sys.argv[1]))' "${HOME}/.local/bin/agy" 2>/dev/null || readlink "${HOME}/.local/bin/agy")
      if [ -n "${RESOLVED_AGY}" ] && [ -x "${RESOLVED_AGY}" ]; then
        ln -sf "${RESOLVED_AGY}" "${HOME}/.local/share/agy-providers/native/agy"
      fi
      rm -f "${HOME}/.local/bin/agy"
    else
      mv -f "${HOME}/.local/bin/agy" "${HOME}/.local/share/agy-providers/native/agy"
    fi
  fi
  cp "${HOME}/.config/ngdtin979-rule/scripts/agy" "${HOME}/.local/bin/agy"
  chmod 755 "${HOME}/.local/bin/agy"
  for TARGET_SCRIPT in \
    "${HOME}/.local/bin/agy" \
    "${HOME}/.local/share/agy-providers/agy_providers.py" \
    "${HOME}/.local/share/agy-providers/agy_models_filler.py" \
    "${HOME}/.local/share/agy-providers/agy_proxy.py" \
    "${HOME}/.local/share/agy-providers/agy_cli.py" ; do
    CARRIAGE_RETURN_COUNT=$(tr -cd '\r' < "${TARGET_SCRIPT}" | wc -c)
    if [ "${CARRIAGE_RETURN_COUNT}" -ne 0 ] ; then
      tr -d '\r' < "${TARGET_SCRIPT}" > "${TARGET_SCRIPT}.lf"
      cat "${TARGET_SCRIPT}.lf" > "${TARGET_SCRIPT}"
      rm -f "${TARGET_SCRIPT}.lf"
    fi
  done
}
install_toolchain
for TARGET_SCRIPT in \
  "${HOME}/.local/bin/agy" \
  "${HOME}/.local/share/agy-providers/agy_providers.py" \
  "${HOME}/.local/share/agy-providers/agy_models_filler.py" \
  "${HOME}/.local/share/agy-providers/agy_proxy.py" \
  "${HOME}/.local/share/agy-providers/agy_cli.py" ; do
  CR_COUNT=$(tr -cd '\r' < "${TARGET_SCRIPT}" | wc -c)
  if [ "${CR_COUNT}" -eq 0 ]; then
    pass "${TARGET_SCRIPT} has zero CR bytes"
  else
    fail "${TARGET_SCRIPT} still has ${CR_COUNT} CR bytes"
  fi
done
if bash -n "${HOME}/.local/bin/agy" ; then
  pass "bash -n clean on ${HOME}/.local/bin/agy"
else
  fail "bash -n failed on ${HOME}/.local/bin/agy"
fi
INSTALLED_MODE=$(ls -l "${HOME}/.local/bin/agy" | cut -c1-10)
if [ "${INSTALLED_MODE}" = "-rwxr-xr-x" ]; then
  pass "installed wrapper kept executable mode (${INSTALLED_MODE})"
else
  fail "installed wrapper mode is ${INSTALLED_MODE}, expected -rwxr-xr-x"
fi
echo "--- provider commands must work with no native agy binary on the machine ---"
HELP_OUTPUT=$("${HOME}/.local/bin/agy" provider help 2>&1 || true)
if printf '%s\n' "${HELP_OUTPUT}" | grep -F "Usage: agy" >/dev/null; then
  pass "agy provider help prints usage banner without native agy"
else
  fail "agy provider help failed without native agy: ${HELP_OUTPUT}"
fi
LIST_OUTPUT=$("${HOME}/.local/bin/agy" provider list 2>&1 || true)
if printf '%s\n' "${LIST_OUTPUT}" | grep -E "^google \| yes \| native" >/dev/null && printf '%s\n' "${LIST_OUTPUT}" | grep -E "^vilao \| no \| proxy" >/dev/null; then
  pass "agy provider list displays google (default) and vilao"
else
  fail "agy provider list missing expected providers: ${LIST_OUTPUT}"
fi
echo "--- vilao provider env uses VILAO_API_KEY, AGY_EXCLUDE_MODELS, and 600 mode cleanly ---"
printf '%s\n' 'sk-vilao-test-key-12345678' | "${HOME}/.local/bin/agy" provider set-key vilao --no-sync >/dev/null
VILAO_KEY_STATUS=$("${HOME}/.local/bin/agy" provider key-status vilao 2>&1 || true)
if printf '%s\n' "${VILAO_KEY_STATUS}" | grep -F "KEY_STATUS: configured" >/dev/null && [ ! -e "${HOME}/.config/agy-vilao-proxy" ]; then
  pass "vilao provider set-key writes isolated state/vilao/env without legacy dir"
else
  fail "vilao provider set-key check failed: ${VILAO_KEY_STATUS}"
fi
VILAO_ENV_MODE=$(ls -l "${HOME}/.config/agy-providers/state/vilao/env" | cut -c1-10)
if [ "${VILAO_ENV_MODE}" = "-rw-------" ]; then
  pass "vilao env file keeps 600 permissions (${VILAO_ENV_MODE})"
else
  fail "vilao env permissions are ${VILAO_ENV_MODE}, expected -rw-------"
fi
rm -f "${HOME}/.config/agy-providers/state/vilao/env"
echo "--- native agy binary preservation and idempotent re-install test ---"
rm -f "${HOME}/.local/bin/agy"
cat > "${HOME}/.local/bin/agy" <<'STUBEOF'
#!/usr/bin/env python3
import json, os, sys
if sys.argv[1:2] == ["--version"]:
    print("agy stub 9.9.9")
    sys.exit(0)
payload = {
    "argv": sys.argv[1:],
    "GEMINI_API_KEY": os.environ.get("GEMINI_API_KEY", ""),
    "GOOGLE_GEMINI_BASE_URL": os.environ.get("GOOGLE_GEMINI_BASE_URL", ""),
}
print("STUB_LAUNCH:" + json.dumps(payload, sort_keys=True))
STUBEOF
chmod 755 "${HOME}/.local/bin/agy"
install_toolchain
install_toolchain
if [ -x "${HOME}/.local/share/agy-providers/native/agy" ] && ! head -c 256 "${HOME}/.local/share/agy-providers/native/agy" | grep -F "AGY_PROVIDER_WRAPPER" >/dev/null; then
  pass "native binary moved safely and preserved across idempotent re-install"
else
  fail "native binary missing or overwritten by wrapper on re-install"
fi
VER_OUT=$("${HOME}/.local/bin/agy" --version 2>&1)
if [ "${VER_OUT}" = "agy stub 9.9.9" ]; then
  pass "agy --version fast-paths directly to native binary"
else
  fail "agy --version returned unexpected output: ${VER_OUT}"
fi
echo "--- key-status must be the falsifiable sync gate ---"
mkdir -p "${HOME}/.config/agy-providers/state/vilao"
printf '%s\n' '{"model":"opc/deepseek-v4.1-flash","customModelsConfig":{"customModels":{"opc/deepseek-v4.1-flash":{"label":"opc/deepseek-v4.1-flash","modelName":"gemini-api://opc/deepseek-v4.1-flash"},"opc/claude-sonnet-4.6":{"label":"opc/claude-sonnet-4.6","modelName":"gemini-api://opc/claude-sonnet-4.6"}}}}' > "${HOME}/.config/agy-providers/state/vilao/settings.json"
KEY_STATUS_OUTPUT=$("${HOME}/.local/bin/agy" provider key-status vilao 2>&1 || true)
REPORTED_MODEL_COUNT=$(printf '%s' "${KEY_STATUS_OUTPUT}" | sed -n 's/^MODELS_COUNT: \([0-9][0-9]*\)$/\1/p' | head -1)
if [ "${REPORTED_MODEL_COUNT}" = "2" ]; then
  pass "agy provider key-status vilao reported MODELS_COUNT: 2"
else
  fail "agy provider key-status reported [${REPORTED_MODEL_COUNT}], expected 2"
fi
echo "--- end-to-end provider routing, PTY selector, add/sync/remove, proxy & hook tests ---"
if python3 -m py_compile \
  "${HOME}/.local/share/agy-providers/agy_providers.py" \
  "${HOME}/.local/share/agy-providers/agy_models_filler.py" \
  "${HOME}/.local/share/agy-providers/agy_proxy.py" \
  "${HOME}/.local/share/agy-providers/agy_cli.py" \
  "${HOME}/.gemini/config/hooks/auto_compact_guard.py"; then
  pass "python3 py_compile succeeded for all Python modules"
else
  fail "python3 py_compile failed"
fi
python3 - "${HOME}/.local/share/agy-providers" "${HOME}" <<'PYEOF'
import http.client
import http.server
import importlib.util
import json
import os
import pty
import select
import subprocess
import sys
import threading
import time
share_dir, home_dir = sys.argv[1], sys.argv[2]
sys.path.insert(0, share_dir)
import agy_models_filler as filler
import agy_providers as providers_mod
import agy_proxy as proxy
agy_bin = os.path.join(home_dir, ".local", "bin", "agy")
non_tty_default = subprocess.run([agy_bin, "-p", "hello"], stdin=subprocess.DEVNULL, text=True, capture_output=True, check=True)
stub_default = json.loads(non_tty_default.stdout.split("STUB_LAUNCH:", 1)[1])
assert stub_default["argv"] == ["-p", "hello"], stub_default
assert stub_default["GEMINI_API_KEY"] == ""
non_tty_quoted = subprocess.run([agy_bin, "-p", "--provider vilao"], stdin=subprocess.DEVNULL, text=True, capture_output=True, check=True)
stub_quoted = json.loads(non_tty_quoted.stdout.split("STUB_LAUNCH:", 1)[1])
assert stub_quoted["argv"] == ["-p", "--provider vilao"] and stub_quoted["GEMINI_API_KEY"] == "", stub_quoted
child_provider_cmd = subprocess.run([agy_bin, "provider", "list"], env={**os.environ, "AGY_WRAPPER_ACTIVE": "1"}, stdin=subprocess.DEVNULL, text=True, capture_output=True, check=True)
assert "google | yes | native" in child_provider_cmd.stdout, child_provider_cmd.stdout
def run_pty(cmd, send_text):
    master_fd, slave_fd = pty.openpty()
    proc = subprocess.Popen(cmd, stdin=slave_fd, stdout=slave_fd, stderr=slave_fd, close_fds=True)
    os.close(slave_fd)
    collected = bytearray()
    sent = False
    deadline = time.time() + 10.0
    try:
        while time.time() < deadline:
            rlist, _, _ = select.select([master_fd], [], [], 0.2)
            if master_fd in rlist:
                try:
                    chunk = os.read(master_fd, 4096)
                except OSError:
                    break
                if not chunk:
                    break
                collected.extend(chunk)
                if not sent and b"Select provider" in collected:
                    os.write(master_fd, send_text.encode("utf-8"))
                    sent = True
            elif proc.poll() is not None:
                break
    finally:
        try:
            os.close(master_fd)
        except OSError:
            pass
    rc = proc.wait(timeout=5)
    return rc, collected.decode("utf-8", "replace")
rc_pty_default, out_pty_default = run_pty([agy_bin, "-p", "pty-google"], "\n")
assert rc_pty_default == 0, out_pty_default
assert "Select provider [1 (google)]" in out_pty_default, out_pty_default
assert '"GEMINI_API_KEY": ""' in out_pty_default, out_pty_default
upstream_calls = []
class StubUpstreamHandler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    def log_message(self, fmt, *args):
        return
    def do_GET(self):
        if self.path == "/v1/models":
            body = json.dumps({
                "data": [
                    {
                        "id": "opc/deepseek-v4.1-flash",
                        "provider_prefix": "opc",
                        "model_type": "text",
                        "pricing_mode": "request",
                        "active": True,
                        "context_length": 131072,
                        "max_completion_tokens": 32768,
                        "model_options": {"supports_tools": True, "supports_vision": False},
                    },
                    {
                        "id": "opc/claude-sonnet-4.6",
                        "provider_prefix": "opc",
                        "model_type": "text",
                        "pricing_mode": "token",
                        "active": True,
                        "top_provider": {"context_length": 200000, "max_completion_tokens": 64000},
                        "architecture": {"input_modalities": ["text", "image"]},
                        "supported_parameters": ["tools", "reasoning"],
                    },
                    {
                        "id": "legacy/blocked-model",
                        "provider_prefix": "legacy",
                        "model_type": "text",
                        "active": True,
                    },
                ]
            }).encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
            return
        self.send_response(404)
        self.end_headers()
    def do_POST(self):
        length = int(self.headers.get("Content-Length") or 0)
        req_obj = json.loads(self.rfile.read(length).decode("utf-8"))
        upstream_calls.append(req_obj)
        if req_obj.get("model") == "opc/primary-503":
            err = json.dumps({"error": {"message": "primary overloaded"}}).encode("utf-8")
            self.send_response(503)
            self.send_header("Content-Type", "application/json")
            self.send_header("Content-Length", str(len(err)))
            self.end_headers()
            self.wfile.write(err)
            return
        for unsupported in ("stream_options", "reasoning_effort"):
            if unsupported in req_obj:
                err = json.dumps({"error": {"message": f"{unsupported} unsupported"}}).encode("utf-8")
                self.send_response(400)
                self.send_header("Content-Type", "application/json")
                self.send_header("Content-Length", str(len(err)))
                self.end_headers()
                self.wfile.write(err)
                return
        sse_body = (
            b'data: {"choices":[{"delta":{"content":"ok"},"index":0}]}\n\n'
            b'data: {"choices":[{"delta":{},"finish_reason":"stop","index":0}],"usage":{"prompt_tokens":3,"completion_tokens":1,"total_tokens":4}}\n\n'
            b"data: [DONE]\n\n"
        )
        self.send_response(200)
        self.send_header("Content-Type", "text/event-stream")
        self.send_header("Content-Length", str(len(sse_body)))
        self.end_headers()
        self.wfile.write(sse_body)
stub_server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), StubUpstreamHandler)
stub_thread = threading.Thread(target=stub_server.serve_forever, daemon=True)
stub_thread.start()
try:
    stub_upstream = f"http://127.0.0.1:{stub_server.server_port}"
    add_res = subprocess.run(
        [agy_bin, "provider", "add", "openrouter", "--upstream", f"{stub_upstream}/v1", "--description", "OpenRouter Stub"],
        text=True,
        capture_output=True,
        check=True,
    )
    assert "ADDED_PROVIDER: openrouter (proxy)" in add_res.stdout, add_res.stdout
    assert "PORT: 18790" in add_res.stdout, add_res.stdout
    set_key_res = subprocess.run(
        [agy_bin, "provider", "set-key", "openrouter"],
        input="or-test-key-987654321\n",
        text=True,
        capture_output=True,
        check=True,
    )
    assert "Total models loaded into /model (unfiltered): 3" in set_key_res.stdout, set_key_res.stdout
    bad_cfg_secret = subprocess.run([agy_bin, "provider", "config", "openrouter", "--set", "AGY_OPENROUTER_API_KEY=nope"], text=True, capture_output=True)
    assert bad_cfg_secret.returncode != 0 and "set-key" in bad_cfg_secret.stderr, bad_cfg_secret.stderr
    bad_cfg_unknown = subprocess.run([agy_bin, "provider", "config", "openrouter", "--set", "AGY_UNKNOWN_OPTION=1"], text=True, capture_output=True)
    assert bad_cfg_unknown.returncode != 0, bad_cfg_unknown.stderr
    cfg_set_res = subprocess.run(
        [
            agy_bin, "provider", "config", "openrouter",
            "--set", "AGY_INCLUDE_MODELS=opc/*",
            "--set", "AGY_EXCLUDE_MODELS=*-sonnet-*",
            "--set", "AGY_MAX_CONTEXT=128000",
            "--set", "AGY_MAX_OUTPUT_TOKENS=32768",
            "--set", "reasoning_effort=high",
            "--model", "opc/deepseek-v4.1-flash",
        ],
        text=True,
        capture_output=True,
        check=True,
    )
    assert "CONFIG_UPDATED: openrouter" in cfg_set_res.stdout, cfg_set_res.stdout
    cfg_json_res = subprocess.run([agy_bin, "provider", "config", "openrouter", "--json"], text=True, capture_output=True, check=True)
    assert "or-test-key-987654321" not in cfg_json_res.stdout
    config_payload = json.loads(cfg_json_res.stdout)
    assert config_payload["settings"]["AGY_MAX_CONTEXT"]["value"] == "128000"
    assert config_payload["settings"]["AGY_MAX_OUTPUT_TOKENS"]["value"] == "32768"
    assert config_payload["settings"]["AGY_REASONING_EFFORT"]["value"] == "high"
    assert config_payload["settings"]["AGY_DEFAULT_MODEL"]["value"] == "opc/deepseek-v4.1-flash"
    or_env_mode = os.stat(os.path.join(home_dir, ".config", "agy-providers", "state", "openrouter", "env")).st_mode & 0o777
    assert or_env_mode == 0o600, oct(or_env_mode)
    key_stat = subprocess.run([agy_bin, "provider", "key-status", "openrouter"], text=True, capture_output=True, check=True)
    assert "KEY_STATUS: configured" in key_stat.stdout and "MODELS_COUNT: 1" in key_stat.stdout, key_stat.stdout
    subprocess.run([agy_bin, "provider", "config", "openrouter", "--unset", "AGY_INCLUDE_MODELS", "--unset", "AGY_EXCLUDE_MODELS"], text=True, capture_output=True, check=True)
    key_stat_all = subprocess.run([agy_bin, "provider", "key-status", "openrouter"], text=True, capture_output=True, check=True)
    assert "MODELS_COUNT: 3" in key_stat_all.stdout, key_stat_all.stdout
    rc_pty_or, out_pty_or = run_pty([agy_bin, "-p", "pty-or"], "openrouter\n")
    assert rc_pty_or == 0, out_pty_or
    assert "STUB_LAUNCH:" in out_pty_or, out_pty_or
    assert '"GEMINI_API_KEY": "proxy-managed"' in out_pty_or, out_pty_or
    assert '"GOOGLE_GEMINI_BASE_URL": "http://127.0.0.1:18790"' in out_pty_or, out_pty_or
    rc_pty_idx, out_pty_idx = run_pty([agy_bin, "-p", "pty-idx"], "3\n")
    assert rc_pty_idx == 0 and '"GOOGLE_GEMINI_BASE_URL": "http://127.0.0.1:18790"' in out_pty_idx, out_pty_idx
    flag_or = subprocess.run([agy_bin, "--provider", "openrouter", "-p", "flag-or"], stdin=subprocess.DEVNULL, text=True, capture_output=True, check=True)
    stub_or = json.loads(flag_or.stdout.split("STUB_LAUNCH:", 1)[1])
    assert stub_or["GOOGLE_GEMINI_BASE_URL"] == "http://127.0.0.1:18790"
    assert "--model" in stub_or["argv"] and "opc/deepseek-v4.1-flash" in stub_or["argv"], stub_or
    subprocess.run([agy_bin, "provider", "default", "openrouter"], check=True, stdout=subprocess.DEVNULL)
    default_or = subprocess.run([agy_bin, "-p", "def-or"], stdin=subprocess.DEVNULL, text=True, capture_output=True, check=True)
    assert '"GOOGLE_GEMINI_BASE_URL": "http://127.0.0.1:18790"' in default_or.stdout
    subprocess.run([agy_bin, "provider", "remove", "openrouter"], check=True, stdout=subprocess.DEVNULL)
    assert subprocess.run([agy_bin, "provider", "default"], text=True, capture_output=True, check=True).stdout.strip() == "google"
    assert proxy.sanitize_error_text("bad auth gsk_secret123456 and mytoken99", "mytoken99") == "bad auth REDACTED_KEY and REDACTED_KEY"
    class DummyServer:
        cache_path = os.path.join(home_dir, ".config", "agy-providers", "state", "vilao", "models_cache.json")
    sample_item = {
        "id": "opc/deepseek-v4.1-flash",
        "provider_prefix": "opc",
        "model_type": "text",
        "pricing_mode": "request",
        "active": True,
        "model_options": {"supports_tools": True, "supports_vision": False},
    }
    slug, entry = filler.build_custom_model_entry(sample_item, 256000)
    assert slug == "opc/deepseek-v4.1-flash" and entry["modelName"] == "gemini-api://opc/deepseek-v4.1-flash"
    mixed_catalog = [
        sample_item,
        {"id": "opc/custom-token-model", "provider_prefix": "opc", "model_type": "text", "pricing_mode": "token", "active": True},
    ]
    os.makedirs(os.path.dirname(DummyServer.cache_path), exist_ok=True)
    with open(DummyServer.cache_path, "w", encoding="utf-8") as fh:
        json.dump({"selected_models": mixed_catalog}, fh)
    proxy.CATALOG_CACHE["mtime"] = -1.0
    _, resolved_model, _ = proxy.resolve_request_route("/v1beta/models/opc%2Fdeepseek-v4.1-flash:streamGenerateContent?alt=sse", DummyServer())
    assert resolved_model == "opc/deepseek-v4.1-flash"
    for bare_alias in ("pro", "flash", "lite"):
        _, bare_resolved, bare_orig = proxy.resolve_request_route(f"/v1beta/models/{bare_alias}:streamGenerateContent?alt=sse", DummyServer())
        assert bare_resolved == "opc/deepseek-v4.1-flash" and bare_orig == bare_alias
    proxy_server = proxy.ProxyHTTPServer(("127.0.0.1", 0), proxy.ProxyRequestHandler)
    proxy_server.provider_id = "openrouter"
    proxy_server.api_key = "or-test-proxy-loopback-key"
    proxy_server.upstream_base = stub_upstream
    proxy_server.upstream_protocol = "auto"
    proxy_server.cache_path = DummyServer.cache_path
    proxy_server.upstream_timeout = 30
    proxy_server.max_output_tokens = 32768
    proxy_server.failover_enabled = True
    proxy_server.fallback_models = ["opc/deepseek-v4.1-flash"]
    proxy_server.cooldown_seconds = 60
    proxy_server.max_retry_wait = 10
    proxy_server.retry_deadline_seconds = 5
    proxy_server.strict_stream_termination = True
    proxy_server.min_interval_ms = 0
    proxy_server.reasoning_effort = ""
    proxy_server.tier_pro_model = "opc/deepseek-v4.1-flash"
    proxy_thread = threading.Thread(target=proxy_server.serve_forever, daemon=True)
    proxy_thread.start()
    try:
        client = http.client.HTTPConnection("127.0.0.1", proxy_server.server_port, timeout=10)
        client.request(
            "POST",
            "/v1beta/models/pro:streamGenerateContent?alt=sse",
            body=json.dumps({
                "contents": [{"role": "user", "parts": [{"text": "hi"}]}],
                "generationConfig": {"maxOutputTokens": 60000, "thinkingConfig": {"thinkingBudget": 4096}},
            }),
            headers={"Content-Type": "application/json"},
        )
        resp = client.getresponse()
        body = resp.read().decode("utf-8")
        assert resp.status == 200 and '"text": "ok"' in body and '"finishReason": "STOP"' in body, (resp.status, body)
        assert len(upstream_calls) == 3, upstream_calls
        assert upstream_calls[0]["model"] == "opc/deepseek-v4.1-flash"
        assert upstream_calls[0]["max_tokens"] == 32768
        assert upstream_calls[0].get("reasoning_effort") == "medium"
        assert "stream_options" not in upstream_calls[1] and upstream_calls[1].get("reasoning_effort") == "medium"
        assert "reasoning_effort" not in upstream_calls[2]
        client.close()
        client_failover = http.client.HTTPConnection("127.0.0.1", proxy_server.server_port, timeout=10)
        client_failover.request(
            "POST",
            "/v1beta/models/opc%2Fprimary-503:streamGenerateContent?alt=sse",
            body=json.dumps({"contents": [{"role": "user", "parts": [{"text": "failover"}]}]}),
            headers={"Content-Type": "application/json"},
        )
        resp_failover = client_failover.getresponse()
        body_failover = resp_failover.read().decode("utf-8")
        assert resp_failover.status == 200 and '"text": "ok"' in body_failover, (resp_failover.status, body_failover)
        client_failover.close()
        client2 = http.client.HTTPConnection("127.0.0.1", proxy_server.server_port, timeout=10)
        client2.request("GET", "/health")
        health_resp = client2.getresponse()
        health_data = json.loads(health_resp.read().decode("utf-8"))
        assert health_resp.status == 200 and health_data["provider"] == "openrouter" and health_data["strict_stream_termination"] is True
        assert health_data["max_output_tokens"] == 32768 and health_data["fallback_models"] == ["opc/deepseek-v4.1-flash"]
        client2.close()
        client3 = http.client.HTTPConnection("127.0.0.1", proxy_server.server_port, timeout=10)
        client3.request("GET", "/stats")
        stats_resp = client3.getresponse()
        stats_data = json.loads(stats_resp.read().decode("utf-8"))
        assert stats_resp.status == 200 and "opc/primary-503 -> opc/deepseek-v4.1-flash" in stats_data["failover_routes"], stats_data
        client3.close()
        client4 = http.client.HTTPConnection("127.0.0.1", proxy_server.server_port, timeout=10)
        client4.request("GET", "/v1beta/models")
        models_resp = client4.getresponse()
        models_data = json.loads(models_resp.read().decode("utf-8"))
        assert models_resp.status == 200 and models_data["models"][0]["outputTokenLimit"] == 32768, models_data
        client4.close()
    finally:
        proxy_server.shutdown()
        proxy_server.server_close()
        proxy.discard_upstream_pool()
finally:
    stub_server.shutdown()
    stub_server.server_close()
with open(os.path.join(home_dir, ".gemini", "config", "hooks.json"), "r", encoding="utf-8") as fh:
    hooks_cfg = json.load(fh)
hook_cmd = hooks_cfg["auto-compact-guard"]["PreInvocation"][0]["command"]
assert hook_cmd == "python3 hooks/auto_compact_guard.py"
spec_h = importlib.util.spec_from_file_location("auto_compact_guard", os.path.join(home_dir, ".gemini", "config", "hooks", "auto_compact_guard.py"))
guard = importlib.util.module_from_spec(spec_h)
spec_h.loader.exec_module(guard)
transcript_test = os.path.join(home_dir, "transcript.jsonl")
artifact_test = os.path.join(home_dir, "artifact_dir")
with open(transcript_test, "w", encoding="utf-8") as fh:
    fh.write(json.dumps({"type": "PLANNER_RESPONSE", "input_tokens": 5000, "cache_read_tokens": 190000}) + "\n")
hook_proc = subprocess.run(
    ["sh", "-c", hook_cmd],
    cwd=os.path.join(home_dir, ".gemini", "config"),
    input=json.dumps({"conversationId": "conv-1", "transcriptPath": transcript_test, "artifactDirectoryPath": artifact_test, "invocationNum": 0, "initialNumSteps": 20}),
    text=True,
    capture_output=True,
    check=True,
)
assert "injectSteps" in json.loads(hook_proc.stdout)
PYEOF
if [ $? -eq 0 ]; then
  pass "provider routing, PTY selector, add/sync/remove, proxy & hook tests passed"
else
  fail "provider routing, PTY selector, add/sync/remove, proxy & hook tests failed"
fi
echo "--- regression guard: every command a Windows user is told to run must have a Windows spelling ---"
AWK_SECTION_PAIRING='
  BEGIN {
    known_count = split(known_list, known_array, " ")
    for (known_index = 1 ; known_index <= known_count ; known_index++) { known_flag[known_array[known_index]] = 1 }
  }
  function flush() {
    split(bash_subcommands, bash_list, " ")
    split(powershell_subcommands, powershell_list, " ")
    for (bash_index in bash_list) {
      if (bash_list[bash_index] == "") { continue }
      found = 0
      for (powershell_index in powershell_list) {
        if (powershell_list[powershell_index] == bash_list[bash_index]) { found = 1 }
      }
      if (found == 0) { printf "%s -> %s\n", section_name, bash_list[bash_index] }
    }
    bash_subcommands = ""
    powershell_subcommands = ""
  }
  /^## / { flush() ; section_name = $0 ; next }
  /^[[:space:]]*```bash[[:space:]]*$/ { in_bash = 1 ; next }
  /^[[:space:]]*```powershell[[:space:]]*$/ { in_powershell = 1 ; next }
  /^[[:space:]]*```[[:space:]]*$/ { in_bash = 0 ; in_powershell = 0 ; next }
  {
    if (in_bash || in_powershell) {
      line = $0
      while (match(line, /agy provider[ \t]+[a-z][a-z-]*/)) {
        token = substr(line, RSTART, RLENGTH)
        sub(/agy provider[ \t]+/, "", token)
        if (token in known_flag) {
          if (in_bash && index(" " bash_subcommands " ", " " token " ") == 0) { bash_subcommands = bash_subcommands " " token }
          if (in_powershell && index(" " powershell_subcommands " ", " " token " ") == 0) { powershell_subcommands = powershell_subcommands " " token }
        }
        line = substr(line, RSTART + RLENGTH)
      }
    }
  }
  END { flush() }
'
UNPAIRED_COMMANDS=$(awk -v known_list=" list default add remove sync models set-key key-status status clear-key start stop restart stats logs help " \
  "${AWK_SECTION_PAIRING}" "${REPO_ROOT}/BOOTSTRAP.md" | sed 's/ -> /: /')
UNPAIRED_COUNT=$(printf '%s' "${UNPAIRED_COMMANDS}" | grep -c . || true)
if [ "${UNPAIRED_COUNT}" -eq 0 ]; then
  pass "every step that runs agy provider in bash also gives the same command for Windows"
else
  fail "agy provider command(s) documented in bash with no Windows form in that same step:"
  printf '%s\n' "${UNPAIRED_COMMANDS}" >&2
fi
if grep -F 'agy.cmd' "${REPO_ROOT}/BOOTSTRAP.md" >/dev/null ; then
  pass "BOOTSTRAP.md names the Windows entry point agy.cmd"
else
  fail "BOOTSTRAP.md never names agy.cmd"
fi
echo "--- regression guard: retired scripts and legacy refs must stay absent ---"
for RETIRED_FILE in \
  "${REPO_ROOT}/scripts/agy-vilao" \
  "${REPO_ROOT}/scripts/agy-vilao.ps1" \
  "${REPO_ROOT}/scripts/agy-vilao.cmd" \
  "${REPO_ROOT}/scripts/agy_vilao_proxy.py" \
  "${REPO_ROOT}/scripts/vilao_models_filler.py" \
  "${REPO_ROOT}/skills/vilao-api/SKILL.md" \
  "${REPO_ROOT}/AGY_VILAO_PROXY.md" ; do
  if [ -e "${RETIRED_FILE}" ]; then
    fail "retired file still exists: ${RETIRED_FILE}"
  fi
done
pass "retired agy-vilao files are absent"
STALE_REFS=$(grep -rnEi "agy-ckey|agy-4gauto|4gauto\.fun|fourgauto|ckey_api_key|agy_ckey_|agy_4gauto_|agy_vilao_ctl|agy_vilao_proxy\.py|vilao_models_filler\.py|proot-distro|termux\.properties|enforce-char-based-input|altscreenmode|bfly/gemini-3\.8-flash" \
  "${REPO_ROOT}/AGENTS.md" "${REPO_ROOT}/ANTIGRAVITY_SETUP.md" "${REPO_ROOT}/AGY_PROVIDERS.md" \
  "${REPO_ROOT}/BOOTSTRAP.md" "${REPO_ROOT}/MEMORY.md" "${REPO_ROOT}/MEMORY_TEMPLATE.md" \
  "${REPO_ROOT}/README.md" "${REPO_ROOT}/skills" "${REPO_ROOT}/hooks" "${REPO_ROOT}/scripts" \
  --exclude-dir="__pycache__" | wc -l || true)
RETIRED_REFS=$(grep -rnEi "skills/vilao-api|AGY_VILAO_PROXY\.md|agy-vilao-proxy|scripts/agy-vilao|agy-vilao\.ps1|agy-vilao\.cmd|\bagy-vilao\b|AGY_VILAO_|VILAO_SURVEY|GEMINI\.md|fast[-_]sync" \
  "${REPO_ROOT}/AGENTS.md" "${REPO_ROOT}/ANTIGRAVITY_SETUP.md" "${REPO_ROOT}/AGY_PROVIDERS.md" \
  "${REPO_ROOT}/BOOTSTRAP.md" "${REPO_ROOT}/MEMORY.md" "${REPO_ROOT}/MEMORY_TEMPLATE.md" \
  "${REPO_ROOT}/README.md" "${REPO_ROOT}/skills" "${REPO_ROOT}/hooks" "${REPO_ROOT}/scripts" \
  --exclude-dir="__pycache__" | wc -l || true)
if [ "${STALE_REFS}" -eq 0 ] && [ "${RETIRED_REFS}" -eq 0 ]; then
  pass "zero retired or stale references across shipped files"
else
  fail "found ${STALE_REFS} stale and ${RETIRED_REFS} retired references across shipped files"
fi
BLANK_FAILURES=0
for CODE_FILE in \
  "${REPO_ROOT}/scripts/agy" \
  "${REPO_ROOT}/scripts/agy.ps1" \
  "${REPO_ROOT}/scripts/agy.cmd" \
  "${REPO_ROOT}/scripts/agy_providers.py" \
  "${REPO_ROOT}/scripts/agy_models_filler.py" \
  "${REPO_ROOT}/scripts/agy_proxy.py" \
  "${REPO_ROOT}/scripts/agy_cli.py" \
  "${REPO_ROOT}/hooks/auto_compact_guard.py" \
  "${REPO_ROOT}/tests/test_bootstrap.sh" ; do
  if [ "$(grep -c '^[[:space:]]*$' "${CODE_FILE}" || true)" -ne 0 ]; then
    fail "blank line found in ${CODE_FILE}"
    BLANK_FAILURES=$((BLANK_FAILURES + 1))
  fi
done
if [ "${BLANK_FAILURES}" -eq 0 ]; then
  pass "zero blank lines in all shipped code and test files"
fi
echo "--- result ---"
if [ "${FAILURES}" -eq 0 ]; then
  echo "ALL_CHECKS_PASSED"
  exit 0
fi
echo "TOTAL_FAILURES=${FAILURES}"
exit 1
