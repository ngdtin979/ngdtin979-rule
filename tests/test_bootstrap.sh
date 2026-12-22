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
echo "TEST_HOME=${TEST_HOME}"
echo "--- preflight: every source the bootstrap copies must exist ---"
for REQUIRED_FILE in \
  "${REPO_ROOT}/AGENTS.md" \
  "${REPO_ROOT}/ANTIGRAVITY_SETUP.md" \
  "${REPO_ROOT}/AGY_VILAO_PROXY.md" \
  "${REPO_ROOT}/MEMORY_TEMPLATE.md" \
  "${REPO_ROOT}/skills/vilao-api/SKILL.md" \
  "${REPO_ROOT}/skills/auto-compact/SKILL.md" \
  "${REPO_ROOT}/hooks/hooks.json" \
  "${REPO_ROOT}/hooks/auto_compact_guard.py" \
  "${REPO_ROOT}/scripts/agy-vilao" \
  "${REPO_ROOT}/scripts/agy-vilao.ps1" \
  "${REPO_ROOT}/scripts/agy-vilao.cmd" \
  "${REPO_ROOT}/scripts/agy_vilao_proxy.py" \
  "${REPO_ROOT}/scripts/vilao_models_filler.py" ; do
  if [ -f "${REQUIRED_FILE}" ]; then
    pass "preflight source exists $(basename "${REQUIRED_FILE}")"
  else
    fail "preflight source missing ${REQUIRED_FILE}"
  fi
done
echo "--- step 2: install root rules, global skills, and auto-compact hook ---"
mkdir -p "${HOME}/.gemini/config/rules" "${HOME}/.gemini/config/skills/vilao-api" "${HOME}/.gemini/config/skills/auto-compact" "${HOME}/.gemini/config/hooks"
cp "${HOME}/.config/ngdtin979-rule/AGENTS.md" "${HOME}/.gemini/AGENTS.md"
cp "${HOME}/.config/ngdtin979-rule/ANTIGRAVITY_SETUP.md" \
   "${HOME}/.config/ngdtin979-rule/AGY_VILAO_PROXY.md" \
   "${HOME}/.config/ngdtin979-rule/MEMORY_TEMPLATE.md" \
   "${HOME}/.gemini/config/rules/"
cp "${HOME}/.config/ngdtin979-rule/skills/vilao-api/SKILL.md" \
   "${HOME}/.gemini/config/skills/vilao-api/SKILL.md"
cp "${HOME}/.config/ngdtin979-rule/skills/auto-compact/SKILL.md" \
   "${HOME}/.gemini/config/skills/auto-compact/SKILL.md"
cp "${HOME}/.config/ngdtin979-rule/hooks/auto_compact_guard.py" \
   "${HOME}/.gemini/config/hooks/auto_compact_guard.py"
cp "${HOME}/.config/ngdtin979-rule/hooks/hooks.json" \
   "${HOME}/.gemini/config/hooks.json"
for INSTALLED in \
  "${HOME}/.gemini/AGENTS.md" \
  "${HOME}/.gemini/config/rules/ANTIGRAVITY_SETUP.md" \
  "${HOME}/.gemini/config/rules/AGY_VILAO_PROXY.md" \
  "${HOME}/.gemini/config/rules/MEMORY_TEMPLATE.md" \
  "${HOME}/.gemini/config/skills/vilao-api/SKILL.md" \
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
echo "--- step 3: install the portable wrapper ---"
mkdir -p "${HOME}/.local/share/agy-vilao-proxy" "${HOME}/.local/bin"
cp "${HOME}/.config/ngdtin979-rule/scripts/vilao_models_filler.py" \
   "${HOME}/.local/share/agy-vilao-proxy/vilao_models_filler.py"
cp "${HOME}/.config/ngdtin979-rule/scripts/agy_vilao_proxy.py" \
   "${HOME}/.local/share/agy-vilao-proxy/agy_vilao_proxy.py"
cp "${HOME}/.config/ngdtin979-rule/scripts/agy-vilao" "${HOME}/.local/bin/agy-vilao"
for TARGET_SCRIPT in "${HOME}/.local/bin/agy-vilao" ; do
  CARRIAGE_RETURN_COUNT=$(tr -cd '\r' < "${TARGET_SCRIPT}" | wc -c)
  if [ "${CARRIAGE_RETURN_COUNT}" -ne 0 ] ; then
    tr -d '\r' < "${TARGET_SCRIPT}" > "${TARGET_SCRIPT}.lf"
    cat "${TARGET_SCRIPT}.lf" > "${TARGET_SCRIPT}"
    rm -f "${TARGET_SCRIPT}.lf"
    echo "NORMALIZED_CRLF_STRIPPED: ${TARGET_SCRIPT} (${CARRIAGE_RETURN_COUNT} CR truoc khi sua)"
  fi
  CARRIAGE_RETURN_COUNT=$(tr -cd '\r' < "${TARGET_SCRIPT}" | wc -c)
  if [ "${CARRIAGE_RETURN_COUNT}" -eq 0 ]; then
    pass "${TARGET_SCRIPT} has zero CR bytes"
  else
    fail "${TARGET_SCRIPT} still has ${CARRIAGE_RETURN_COUNT} CR bytes"
  fi
  if bash -n "${TARGET_SCRIPT}" ; then
    pass "bash -n clean on ${TARGET_SCRIPT}"
  else
    fail "bash -n failed on ${TARGET_SCRIPT}"
  fi
  FIRST_LINE_INTERPRETER=$(head -1 "${TARGET_SCRIPT}" | tr -d '\r')
  if [ "${FIRST_LINE_INTERPRETER}" = "#!/usr/bin/env bash" ]; then
    pass "${TARGET_SCRIPT} shebang runs with no CR in the interpreter name"
  else
    fail "${TARGET_SCRIPT} shebang is not clean: ${FIRST_LINE_INTERPRETER}"
  fi
done
chmod 755 "${HOME}/.local/bin/agy-vilao"
INSTALLED_MODE=$(ls -l "${HOME}/.local/bin/agy-vilao" | cut -c1-10)
if [ "${INSTALLED_MODE}" = "-rwxr-xr-x" ]; then
  pass "installed wrapper kept its executable bit after normalisation (${INSTALLED_MODE})"
else
  fail "installed wrapper mode is ${INSTALLED_MODE}, expected -rwxr-xr-x"
fi
echo "--- the wrapper must reach its own help text, which is a real assertion ---"
HELP_OUTPUT=$("${HOME}/.local/bin/agy-vilao" help 2>&1 || true)
if printf '%s' "${HELP_OUTPUT}" | grep -q "Usage: agy-vilao"; then
  pass "agy-vilao help prints the documented usage banner"
else
  fail "agy-vilao help did not print the usage banner, got: ${HELP_OUTPUT}"
fi
if printf '%s' "${HELP_OUTPUT}" | grep -q "clear-key"; then
  pass "agy-vilao help lists the clear-key subcommand"
else
  fail "agy-vilao help does not list clear-key"
fi
if printf '%s' "${HELP_OUTPUT}" | grep -q "https://api.vilao.ai"; then
  pass "agy-vilao help documents https://api.vilao.ai"
else
  fail "agy-vilao help does not document https://api.vilao.ai"
fi
echo "--- help and key-status must work even with no agy binary on the machine ---"
if printf '%s' "${HELP_OUTPUT}" | grep -q "agy binary not found"; then
  fail "agy-vilao help demanded the agy binary before printing usage"
else
  pass "agy-vilao help does not require the agy binary"
fi
echo "--- key-status must be the falsifiable sync gate, not a model line count ---"
mkdir -p "${HOME}/.config/agy-vilao-proxy"
printf '%s\n' '{"model":"opc/deepseek-v4.1-flash","customModelsConfig":{"customModels":{"opc/deepseek-v4.1-flash":{"label":"opc/deepseek-v4.1-flash","modelName":"gemini-api://opc/deepseek-v4.1-flash"},"opc/claude-sonnet-4.6":{"label":"opc/claude-sonnet-4.6","modelName":"gemini-api://opc/claude-sonnet-4.6"}}}}' > "${HOME}/.config/agy-vilao-proxy/settings.json"
KEY_STATUS_OUTPUT=$("${HOME}/.local/bin/agy-vilao" key-status 2>&1 || true)
if printf '%s' "${KEY_STATUS_OUTPUT}" | grep -q "MODELS_COUNT:"; then
  pass "key-status reports a MODELS_COUNT field that Step 5 can gate on"
else
  fail "key-status does not report MODELS_COUNT, Step 5 has nothing falsifiable to assert"
fi
REPORTED_MODEL_COUNT=$(printf '%s' "${KEY_STATUS_OUTPUT}" | sed -n 's/^MODELS_COUNT: \([0-9][0-9]*\)$/\1/p' | head -1)
if [ "${REPORTED_MODEL_COUNT}" = "2" ]; then
  pass "key-status counted the 2 synced models written to settings.json"
else
  fail "key-status reported MODELS_COUNT as [${REPORTED_MODEL_COUNT}], expected 2"
fi
echo "--- vilao filler and proxy syntax + Vilao schema parse check ---"
if python3 -m py_compile "${HOME}/.local/share/agy-vilao-proxy/vilao_models_filler.py" "${HOME}/.local/share/agy-vilao-proxy/agy_vilao_proxy.py"; then
  pass "python3 py_compile succeeded for filler and proxy"
else
  fail "python3 py_compile failed"
fi
python3 - "${HOME}/.local/share/agy-vilao-proxy/vilao_models_filler.py" "${HOME}/.local/share/agy-vilao-proxy/agy_vilao_proxy.py" "${HOME}" <<'PYEOF'
import importlib.util, json, os, sys, tempfile
filler_path, proxy_path, home_dir = sys.argv[1], sys.argv[2], sys.argv[3]
spec_f = importlib.util.spec_from_file_location("vilao_models_filler", filler_path)
filler = importlib.util.module_from_spec(spec_f)
spec_f.loader.exec_module(filler)
spec_p = importlib.util.spec_from_file_location("agy_vilao_proxy", proxy_path)
proxy = importlib.util.module_from_spec(spec_p)
spec_p.loader.exec_module(proxy)
assert filler.DEFAULT_UPSTREAM_BASE == "https://api.vilao.ai"
assert proxy.DEFAULT_UPSTREAM_BASE == "https://api.vilao.ai"
assert filler.normalize_upstream_root("https://api.vilao.ai/v1/") == "https://api.vilao.ai"
assert proxy.normalize_upstream_root("https://api.vilao.ai/v1") == "https://api.vilao.ai"
sample_item = {
    "id": "opc/deepseek-v4.1-flash",
    "provider_prefix": "opc",
    "model_type": "text",
    "pricing_mode": "request",
    "active": True,
    "model_options": {"supports_tools": True, "supports_vision": False},
}
slug, entry = filler.build_custom_model_entry(sample_item, 256000)
assert slug == "opc/deepseek-v4.1-flash"
assert entry["modelName"] == "gemini-api://opc/deepseek-v4.1-flash"
assert entry["modelFeatures"]["supportsImages"] is False
assert entry["modelFeatures"]["supportsToolCalls"] is True
class DummyServer:
    pass
extra_models = filler.parse_extra_models(json.dumps([{"id": "opc/custom-model", "context": 262144, "model_options": {"supports_tools": True}}]))
assert [item["id"] for item in extra_models] == ["opc/custom-model"], extra_models
assert extra_models[0]["source"] == "extra"
assert filler.parse_extra_models("not json") == []
assert filler.parse_extra_models("[\"opc/only-an-id\"]")[0]["id"] == "opc/only-an-id"
assert filler.parse_exclude_models("vendor/a, vendor/b,vendor/a") == ["vendor/a", "vendor/b"]
assert filler.parse_exclude_models('["vendor/b", "vendor/a"]') == ["vendor/a", "vendor/b"]
extra_slug, extra_entry = filler.build_custom_model_entry(extra_models[0], 256000)
assert extra_slug == "opc/custom-model"
assert extra_entry["modelName"] == "gemini-api://opc/custom-model"
assert extra_entry["maxTokens"] == 256000
cache_file = os.path.join(home_dir, ".config", "agy-vilao-proxy", "models_cache.json")
mixed_catalog = [
    sample_item,
    {
        "id": "opc/custom-token-model",
        "provider_prefix": "opc",
        "model_type": "text",
        "pricing_mode": "token",
        "active": True,
        "model_options": {"supports_tools": True, "supports_vision": True},
    },
]
with open(cache_file, "w", encoding="utf-8") as fh:
    json.dump({"selected_models": mixed_catalog}, fh)
proxy.DEFAULT_CACHE_PATH = cache_file
proxy.CATALOG_CACHE["mtime"] = -1.0
clean_path, resolved_model, orig = proxy.resolve_request_route("/v1beta/models/opc%2Fdeepseek-v4.1-flash:streamGenerateContent?alt=sse", DummyServer())
assert resolved_model == "opc/deepseek-v4.1-flash", (clean_path, resolved_model)
assert orig == ""
alias_path, alias_pro, alias_orig = proxy.resolve_request_route("/v1beta/models/gemini-3.1-pro-high:streamGenerateContent?alt=sse", DummyServer())
assert alias_pro == "opc/deepseek-v4.1-flash", (alias_path, alias_pro)
assert alias_orig == "gemini-3.1-pro-high"
for bare_alias in ("pro", "flash", "lite"):
    bare_path, bare_resolved, bare_orig = proxy.resolve_request_route(f"/v1beta/models/{bare_alias}:streamGenerateContent?alt=sse", DummyServer())
    assert bare_resolved == "opc/deepseek-v4.1-flash", (bare_alias, bare_path, bare_resolved)
    assert bare_orig == bare_alias
sig_one = filler.compute_extra_models_signature([{"id": "opc/custom-model", "context": 131072}])
sig_two = filler.compute_extra_models_signature([{"id": "opc/custom-model", "context": 262144}])
assert sig_one != sig_two
test_settings = os.path.join(home_dir, ".config", "agy-vilao-proxy", "test_cache_settings.json")
test_cache = os.path.join(home_dir, ".config", "agy-vilao-proxy", "test_cache.json")
with open(test_settings, "w", encoding="utf-8") as fh:
    json.dump({"model": "opc/deepseek-v4.1-flash"}, fh)
now_ts = 1000000.0
with open(test_cache, "w", encoding="utf-8") as fh:
    json.dump({
        "schema_version": filler.SCHEMA_VERSION,
        "generated_at": now_ts,
        "max_context_cap": 256000,
        "upstream_base": "https://api.vilao.ai",
        "extra_model_ids": ["opc/custom-model"],
        "extra_models_signature": sig_one,
        "exclude_models": [],
        "selected_models": mixed_catalog,
    }, fh)
assert filler.is_cache_fresh(test_cache, test_settings, 300, now_ts + 10, 256000, "https://api.vilao.ai", ["opc/custom-model"], sig_one, []) is True
assert filler.is_cache_fresh(test_cache, test_settings, 300, now_ts + 10, 256000, "https://api.vilao.ai", ["opc/custom-model"], sig_two, []) is False
assert filler.is_cache_fresh(test_cache, test_settings, 300, now_ts + 10, 256000, "https://api.vilao.ai", ["opc/custom-model"], sig_one, ["opc/custom-token-model"]) is False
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
    fh.write(json.dumps({"type": "PLANNER_RESPONSE", "input_tokens": 5000, "cache_read_tokens": 40000}) + "\n")
assert guard.evaluate_hook({"conversationId": "conv-1", "transcriptPath": transcript_test, "artifactDirectoryPath": artifact_test, "invocationNum": 0, "initialNumSteps": 10}) == {}
with open(transcript_test, "a", encoding="utf-8") as fh:
    fh.write(json.dumps({"type": "PLANNER_RESPONSE", "input_tokens": 5000, "cache_read_tokens": 190000}) + "\n")
assert guard.evaluate_hook({"conversationId": "conv-1", "transcriptPath": transcript_test, "artifactDirectoryPath": artifact_test, "invocationNum": 1, "initialNumSteps": 20}) == {}
import subprocess
hook_proc = subprocess.run(
    ["sh", "-c", hook_cmd],
    cwd=os.path.join(home_dir, ".gemini", "config"),
    input=json.dumps({"conversationId": "conv-1", "transcriptPath": transcript_test, "artifactDirectoryPath": artifact_test, "invocationNum": 0, "initialNumSteps": 20}),
    text=True,
    capture_output=True,
    check=True,
)
hook_out = json.loads(hook_proc.stdout)
assert "injectSteps" in hook_out and "[auto-compact]" in hook_out["injectSteps"][0]["systemMessage"]["systemMessage"]
assert guard.evaluate_hook({"conversationId": "conv-1", "transcriptPath": transcript_test, "artifactDirectoryPath": artifact_test, "invocationNum": 0, "initialNumSteps": 25}) == {}
with open(transcript_test, "a", encoding="utf-8") as fh:
    fh.write(json.dumps({"type": "PLANNER_RESPONSE", "input_tokens": 2000, "cache_read_tokens": 28000}) + "\n")
assert guard.evaluate_hook({"conversationId": "conv-1", "transcriptPath": transcript_test, "artifactDirectoryPath": artifact_test, "invocationNum": 0, "initialNumSteps": 30}) == {}
with open(transcript_test, "a", encoding="utf-8") as fh:
    fh.write(json.dumps({"type": "PLANNER_RESPONSE", "input_tokens": 5000, "cache_read_tokens": 190000}) + "\n")
hook_out_retriggered = guard.evaluate_hook({"conversationId": "conv-1", "transcriptPath": transcript_test, "artifactDirectoryPath": artifact_test, "invocationNum": 0, "initialNumSteps": 32})
assert "injectSteps" in hook_out_retriggered
import http.client, http.server, threading
class FakeConn:
    def __init__(self):
        self.sock = object()
        self.closed = False
    def close(self):
        self.closed = True
        self.sock = None
class FakeResp:
    def __init__(self, will_close, is_closed):
        self.status = 200
        self.headers = {}
        self.will_close = will_close
        self._is_closed = is_closed
    def isclosed(self):
        return self._is_closed
    def close(self):
        self._is_closed = True
proxy.discard_upstream_pool()
unread_conn = FakeConn()
proxy.PooledUpstreamResponse(unread_conn, FakeResp(will_close=False, is_closed=False), "http://127.0.0.1:9").close()
assert unread_conn.closed is True and not proxy.UPSTREAM_IDLE_POOL.get("http://127.0.0.1:9")
closing_conn = FakeConn()
proxy.PooledUpstreamResponse(closing_conn, FakeResp(will_close=True, is_closed=True), "http://127.0.0.1:9").close()
assert closing_conn.closed is True and not proxy.UPSTREAM_IDLE_POOL.get("http://127.0.0.1:9")
reusable_conn = FakeConn()
proxy.PooledUpstreamResponse(reusable_conn, FakeResp(will_close=False, is_closed=True), "http://127.0.0.1:9").close()
assert reusable_conn.closed is False and len(proxy.UPSTREAM_IDLE_POOL.get("http://127.0.0.1:9", [])) == 1
proxy.discard_upstream_pool()
upstream_calls = []
class StubUpstreamHandler(http.server.BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"
    def log_message(self, fmt, *args):
        return
    def do_POST(self):
        length = int(self.headers.get("Content-Length") or 0)
        req_obj = json.loads(self.rfile.read(length).decode("utf-8"))
        upstream_calls.append(req_obj)
        if "stream_options" in req_obj:
            err = json.dumps({"error": {"message": "stream_options unsupported"}}).encode("utf-8")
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
proxy_server = proxy.ProxyHTTPServer(("127.0.0.1", 0), proxy.ProxyRequestHandler)
proxy_server.api_key = "sk-test-proxy-loopback-key"
proxy_server.upstream_base = f"http://127.0.0.1:{stub_server.server_port}"
proxy_server.upstream_protocol = "auto"
proxy_server.upstream_timeout = 30
proxy_server.failover_enabled = True
proxy_server.cooldown_seconds = 60
proxy_server.max_retry_wait = 10
proxy_server.retry_deadline_seconds = 5
proxy_server.strict_stream_termination = True
proxy_server.min_interval_ms = 0
proxy_thread = threading.Thread(target=proxy_server.serve_forever, daemon=True)
proxy_thread.start()
try:
    dead_conn = http.client.HTTPConnection("127.0.0.1", stub_server.server_port, timeout=5)
    dead_conn.connect()
    dead_conn.sock.close()
    proxy.UPSTREAM_IDLE_POOL[proxy_server.upstream_base] = [dead_conn]
    client = http.client.HTTPConnection("127.0.0.1", proxy_server.server_port, timeout=10)
    client.request("POST", "/v1beta/models/pro:streamGenerateContent?alt=sse", body=json.dumps({"contents": [{"role": "user", "parts": [{"text": "hi"}]}]}), headers={"Content-Type": "application/json"})
    resp = client.getresponse()
    body = resp.read().decode("utf-8")
    assert resp.status == 200, (resp.status, body)
    assert '"text": "ok"' in body and '"finishReason": "STOP"' in body, body
    assert len(upstream_calls) == 2 and upstream_calls[0]["model"] == "opc/deepseek-v4.1-flash"
    assert "stream_options" in upstream_calls[0] and "stream_options" not in upstream_calls[1]
    client.close()
    client2 = http.client.HTTPConnection("127.0.0.1", proxy_server.server_port, timeout=10)
    client2.request("GET", "/health")
    health_resp = client2.getresponse()
    health_data = json.loads(health_resp.read().decode("utf-8"))
    assert health_resp.status == 200 and health_data["strict_stream_termination"] is True
    client2.close()
finally:
    proxy_server.shutdown()
    proxy_server.server_close()
    stub_server.shutdown()
    stub_server.server_close()
    proxy.discard_upstream_pool()
PYEOF
if [ $? -eq 0 ]; then
  pass "vilao filler and proxy handle Vilao model IDs and options cleanly"
else
  fail "vilao filler and proxy unit assertions failed"
fi
echo "--- regression guard: model listing includes agy builtins, so it cannot gate sync ---"
if grep -q "gemini-4-neon" "${REPO_ROOT}/scripts/agy-vilao" ; then
  fail "wrapper hardcodes a builtin model name, the builtins assumption must be revisited"
else
  pass "builtin model names are absent from the wrapper, so models output comes from agy itself"
fi
echo "--- installed tree ---"
find "${HOME}/.gemini" "${HOME}/.local" -type f | sort | while read -r INSTALLED_FILE ; do
  echo "  $(wc -c < "${INSTALLED_FILE}") ${INSTALLED_FILE#${HOME}/}"
done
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
      while (match(line, /agy-vilao[ \t]+[a-z][a-z-]*/)) {
        token = substr(line, RSTART, RLENGTH)
        sub(/agy-vilao[ \t]+/, "", token)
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
UNPAIRED_COMMANDS=$(awk -v known_list=" sync models set-key key-status clear-key start stop restart status stats logs help run " \
  "${AWK_SECTION_PAIRING}" "${REPO_ROOT}/BOOTSTRAP.md" | sed 's/ -> /: /')
UNPAIRED_COUNT=$(printf '%s' "${UNPAIRED_COMMANDS}" | grep -c . || true)
if [ "${UNPAIRED_COUNT}" -eq 0 ]; then
  pass "every step that runs agy-vilao in bash also gives the same command for Windows"
else
  fail "agy-vilao command(s) documented in bash with no Windows form in that same step:"
  printf '%s\n' "${UNPAIRED_COMMANDS}" | while read -r UNPAIRED_LINE ; do
    echo "  ${UNPAIRED_LINE}" >&2
  done
fi
if grep -q 'agy-vilao\.cmd' "${REPO_ROOT}/BOOTSTRAP.md" ; then
  pass "BOOTSTRAP.md names the Windows entry point agy-vilao.cmd"
else
  fail "BOOTSTRAP.md never names agy-vilao.cmd, so a Windows user has no runnable command"
fi
if grep -qi 'exit 127' "${REPO_ROOT}/BOOTSTRAP.md" ; then
  pass "BOOTSTRAP.md records the measured 127 failure that the Windows form prevents"
else
  fail "BOOTSTRAP.md does not record the measured failure mode"
fi
echo "--- regression guard: legacy refs and Termux agy ctl must stay absent ---"
if [ -e "${REPO_ROOT}/scripts/agy_vilao_ctl.sh" ]; then
  fail "scripts/agy_vilao_ctl.sh should have been removed"
else
  pass "scripts/agy_vilao_ctl.sh is absent"
fi
if grep -q "AGY_VILAO_EXTRA_MODELS" "${REPO_ROOT}/scripts/agy-vilao.ps1" && grep -q "AGY_VILAO_EXCLUDE_MODELS" "${REPO_ROOT}/scripts/agy-vilao.ps1" && ! grep -q "AGY_VILAO_FALLBACK_MODELS" "${REPO_ROOT}/scripts/agy-vilao.ps1"; then
  pass "agy-vilao.ps1 supports AGY_VILAO_EXTRA_MODELS and AGY_VILAO_EXCLUDE_MODELS without legacy fallback model vars"
else
  fail "agy-vilao.ps1 optional env vars are out of sync"
fi
STALE_REFS=$(grep -rnEi "agy-ckey|agy-4gauto|4gauto\.fun|fourgauto|ckey_api_key|agy_ckey_|agy_4gauto_|agy_vilao_ctl|proot-distro|termux\.properties|enforce-char-based-input|altscreenmode|bfly/gemini-3\.8-flash" \
  "${REPO_ROOT}/AGENTS.md" "${REPO_ROOT}/ANTIGRAVITY_SETUP.md" "${REPO_ROOT}/AGY_VILAO_PROXY.md" \
  "${REPO_ROOT}/BOOTSTRAP.md" "${REPO_ROOT}/MEMORY.md" "${REPO_ROOT}/MEMORY_TEMPLATE.md" \
  "${REPO_ROOT}/README.md" "${REPO_ROOT}/skills" "${REPO_ROOT}/hooks" "${REPO_ROOT}/scripts" \
  --exclude-dir="__pycache__" | wc -l || true)
if [ "${STALE_REFS}" -eq 0 ]; then
  pass "zero legacy, Termux/PRoot agy, or bfly/gemini-3.8-flash references across shipped files"
else
  fail "found ${STALE_REFS} stale references across shipped files"
fi
BLANK_FAILURES=0
for CODE_FILE in \
  "${REPO_ROOT}/scripts/agy-vilao" \
  "${REPO_ROOT}/scripts/agy-vilao.ps1" \
  "${REPO_ROOT}/scripts/agy-vilao.cmd" \
  "${REPO_ROOT}/scripts/agy_vilao_proxy.py" \
  "${REPO_ROOT}/scripts/vilao_models_filler.py" \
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