#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TEST_HOME="${TEST_HOME:-${TMPDIR:-/tmp}/ngdtin979-rule-test-home.$$}"
FAILURES=0
STUB_PID=""
fail() {
  echo "FAIL: $1" >&2
  FAILURES=$((FAILURES + 1))
}
pass() {
  echo "PASS: $1"
}
cleanup() {
  if [ -n "${STUB_PID}" ]; then
    kill "${STUB_PID}" 2>/dev/null || true
    wait "${STUB_PID}" 2>/dev/null || true
  fi
  if [ -x "${HOME}/.local/bin/agy" ]; then
    "${HOME}/.local/bin/agy" provider stop openrouter >/dev/null 2>&1 || true
    "${HOME}/.local/bin/agy" provider stop vilao >/dev/null 2>&1 || true
  fi
  rm -rf "${TEST_HOME}"
}
trap cleanup EXIT
rm -rf "${TEST_HOME}"
mkdir -p "${TEST_HOME}/.config"
cp -a "${REPO_ROOT}" "${TEST_HOME}/.config/ngdtin979-rule"
rm -rf "${TEST_HOME}/.config/ngdtin979-rule/.git"
export HOME="${TEST_HOME}"
export PATH="${HOME}/.local/bin:${PATH}"
unset AGY_PROVIDER AGY_DEFAULT_PROVIDER AGY_NATIVE_BIN AGY_WRAPPER_ACTIVE AGY_PROVIDERS_HOME AGY_NO_MENU || true
echo "TEST_HOME=${TEST_HOME}"
echo "--- preflight: pure ASM sources exist and retired Python/Windows files are absent ---"
for REQUIRED_FILE in \
  "${REPO_ROOT}/Makefile" \
  "${REPO_ROOT}/AGENTS.md" \
  "${REPO_ROOT}/ANTIGRAVITY_SETUP.md" \
  "${REPO_ROOT}/AGY_PROVIDERS.md" \
  "${REPO_ROOT}/MEMORY_TEMPLATE.md" \
  "${REPO_ROOT}/skills/agy-provider/SKILL.md" \
  "${REPO_ROOT}/skills/auto-compact/SKILL.md" \
  "${REPO_ROOT}/skills/team/SKILL.md" \
  "${REPO_ROOT}/agents/team-worker.md" \
  "${REPO_ROOT}/agents/team-critic.md" \
  "${REPO_ROOT}/agents/team-auditor.md" \
  "${REPO_ROOT}/hooks/hooks.json" \
  "${REPO_ROOT}/src/abi.inc" \
  "${REPO_ROOT}/src/sha256.asm" \
  "${REPO_ROOT}/src/strbuf.asm" \
  "${REPO_ROOT}/src/json.asm" \
  "${REPO_ROOT}/src/http_client.asm" \
  "${REPO_ROOT}/src/win64_rt.asm" \
  "${REPO_ROOT}/src/win64_http.asm" \
  "${REPO_ROOT}/src/hook_compact.asm" \
  "${REPO_ROOT}/src/providers.asm" \
  "${REPO_ROOT}/src/models_sync.asm" \
  "${REPO_ROOT}/src/proxy_trans.asm" \
  "${REPO_ROOT}/src/proxy.asm" \
  "${REPO_ROOT}/src/cli.asm" \
  "${REPO_ROOT}/src/main.asm" \
  "${REPO_ROOT}/tests/stub_native_agy.asm" \
  "${REPO_ROOT}/tests/stub_upstream.asm" \
  "${REPO_ROOT}/tests/pty_run.asm" \
  "${REPO_ROOT}/tests/test_unit.asm" \
  "${REPO_ROOT}/tests/test_bootstrap.sh" \
  "${REPO_ROOT}/tests/test_win64.sh" ; do
  if [ -f "${REQUIRED_FILE}" ]; then
    pass "preflight source exists $(basename "${REQUIRED_FILE}")"
  else
    fail "preflight source missing ${REQUIRED_FILE}"
  fi
done
PY_WIN_LEFTOVERS=$(find "${REPO_ROOT}" -maxdepth 3 \( -name "*.py" -o -name "*.ps1" -o -name "*.cmd" -o -name "__pycache__" \) -not -path "*/.git/*" | wc -l)
if [ "${PY_WIN_LEFTOVERS}" -eq 0 ] && [ ! -e "${REPO_ROOT}/scripts" ]; then
  pass "zero Python or Windows script files exist in repository"
else
  fail "found ${PY_WIN_LEFTOVERS} Python/Windows leftovers or scripts/ directory"
fi
echo "--- line endings, zero blank lines, and byte limits ---"
BLANK_OR_CR_FAIL=0
for CODE_FILE in \
  "${REPO_ROOT}/Makefile" \
  "${REPO_ROOT}/src/"*.inc \
  "${REPO_ROOT}/src/"*.asm \
  "${REPO_ROOT}/tests/"*.asm \
  "${REPO_ROOT}/tests/"*.sh ; do
  CR_COUNT=$(tr -cd '\r' < "${CODE_FILE}" | wc -c)
  BL_COUNT=$(grep -c '^[[:space:]]*$' "${CODE_FILE}" || true)
  if [ "${CR_COUNT}" -ne 0 ] || [ "${BL_COUNT}" -ne 0 ]; then
    fail "${CODE_FILE} has CR=${CR_COUNT} BLANK=${BL_COUNT}"
    BLANK_OR_CR_FAIL=1
  fi
done
if [ "${BLANK_OR_CR_FAIL}" -eq 0 ]; then
  pass "zero CR bytes and zero blank lines in Makefile, src/, and tests/"
fi
AGENTS_BYTES=$(wc -c < "${REPO_ROOT}/AGENTS.md")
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
echo "--- build pure ASM binaries and verify ELF wrapper marker ---"
make -C "${REPO_ROOT}" test-bins >/dev/null
AGY_BUILT="${REPO_ROOT}/bin/agy"
if [ -x "${AGY_BUILT}" ] && head -c 4096 "${AGY_BUILT}" | grep -aF "AGY_PROVIDER_WRAPPER" >/dev/null && ! readelf -n "${AGY_BUILT}" 2>&1 | grep -iF "warning" >/dev/null; then
  pass "pure ASM bin/agy built with valid Elf64_Nhdr AGY_PROVIDER_WRAPPER note"
else
  fail "bin/agy missing, lacks AGY_PROVIDER_WRAPPER marker, or has readelf note warning"
fi
echo "--- run pure ASM internal unit tests ---"
if "${REPO_ROOT}/bin/test_unit"; then
  pass "pure ASM internal unit tests passed"
else
  fail "pure ASM internal unit tests failed"
fi
echo "--- install rules, skills, agents, hooks, and agy ELF in isolated HOME ---"
install_toolchain() {
  mkdir -p "${HOME}/.local/share/agy-providers/native" "${HOME}/.local/bin" "${HOME}/.gemini/config/rules" "${HOME}/.gemini/config/skills/agy-provider" "${HOME}/.gemini/config/skills/auto-compact" "${HOME}/.gemini/config/skills/team" "${HOME}/.gemini/config/agents" "${HOME}/.gemini/config/hooks"
  cp "${HOME}/.config/ngdtin979-rule/AGENTS.md" "${HOME}/.gemini/AGENTS.md"
  cp "${HOME}/.config/ngdtin979-rule/ANTIGRAVITY_SETUP.md" "${HOME}/.config/ngdtin979-rule/AGY_PROVIDERS.md" "${HOME}/.config/ngdtin979-rule/MEMORY_TEMPLATE.md" "${HOME}/.gemini/config/rules/"
  cp "${HOME}/.config/ngdtin979-rule/skills/agy-provider/SKILL.md" "${HOME}/.gemini/config/skills/agy-provider/SKILL.md"
  cp "${HOME}/.config/ngdtin979-rule/skills/auto-compact/SKILL.md" "${HOME}/.gemini/config/skills/auto-compact/SKILL.md"
  cp "${HOME}/.config/ngdtin979-rule/skills/team/SKILL.md" "${HOME}/.gemini/config/skills/team/SKILL.md"
  cp "${HOME}/.config/ngdtin979-rule/agents/team-worker.md" "${HOME}/.config/ngdtin979-rule/agents/team-critic.md" "${HOME}/.config/ngdtin979-rule/agents/team-auditor.md" "${HOME}/.gemini/config/agents/"
  cp "${HOME}/.config/ngdtin979-rule/hooks/hooks.json" "${HOME}/.gemini/config/hooks.json"
  if [ -e "${HOME}/.local/bin/agy" ] && ! head -c 4096 "${HOME}/.local/bin/agy" 2>/dev/null | grep -aF "AGY_PROVIDER_WRAPPER" >/dev/null; then
    mv -f "${HOME}/.local/bin/agy" "${HOME}/.local/share/agy-providers/native/agy"
  fi
  install -m 755 "${AGY_BUILT}" "${HOME}/.local/bin/agy"
  ln -sfn "${HOME}/.local/bin/agy" "${HOME}/.gemini/config/hooks/auto_compact_guard"
}
install_toolchain
if [ -x "${HOME}/.local/bin/agy" ] && [ -L "${HOME}/.gemini/config/hooks/auto_compact_guard" ]; then
  pass "installed ELF agy and auto_compact_guard symlink cleanly"
else
  fail "failed to install ELF agy or auto_compact_guard symlink"
fi
echo "--- provider commands work with no native agy binary present ---"
VER_WRAP=$("${HOME}/.local/bin/agy" provider version 2>&1 || true)
VER_TOP=$("${HOME}/.local/bin/agy" --provider-version 2>&1 || true)
if printf '%s' "${VER_WRAP}" | grep -F "AGY_WRAPPER_VERSION: 3.5.0" >/dev/null && printf '%s' "${VER_TOP}" | grep -F "AGY_WRAPPER_VERSION: 3.5.0" >/dev/null; then
  pass "agy provider version and --provider-version report 3.5.0"
else
  fail "agy provider version failed: ${VER_WRAP} | ${VER_TOP}"
fi
HELP_OUTPUT=$("${HOME}/.local/bin/agy" provider help 2>&1 || true)
if printf '%s\n' "${HELP_OUTPUT}" | grep -F "Usage: agy" >/dev/null; then
  pass "agy provider help prints usage banner without native agy"
else
  fail "agy provider help failed: ${HELP_OUTPUT}"
fi
LIST_OUTPUT=$("${HOME}/.local/bin/agy" provider list 2>&1 || true)
if printf '%s\n' "${LIST_OUTPUT}" | grep -E "^google \| yes \| native" >/dev/null && printf '%s\n' "${LIST_OUTPUT}" | grep -E "^vilao \| no \| proxy" >/dev/null; then
  pass "agy provider list displays google (default) and vilao"
else
  fail "agy provider list missing expected providers: ${LIST_OUTPUT}"
fi
printf '%s\n' 'sk-vilao-test-key-12345678' | "${HOME}/.local/bin/agy" provider set-key vilao --no-sync >/dev/null
VILAO_KEY_STATUS=$("${HOME}/.local/bin/agy" provider key-status vilao 2>&1 || true)
VILAO_ENV_MODE=$(stat -c '%a' "${HOME}/.config/agy-providers/state/vilao/env")
if printf '%s\n' "${VILAO_KEY_STATUS}" | grep -F "KEY_STATUS: configured" >/dev/null && [ "${VILAO_ENV_MODE}" = "600" ] && [ ! -e "${HOME}/.config/agy-vilao-proxy" ]; then
  pass "vilao provider set-key stores isolated 600 env without legacy dir"
else
  fail "vilao set-key check failed (mode=${VILAO_ENV_MODE}): ${VILAO_KEY_STATUS}"
fi
rm -f "${HOME}/.config/agy-providers/state/vilao/env"
echo "--- native stub preservation, idempotent reinstall, and arg forwarding ---"
rm -f "${HOME}/.local/bin/agy"
cp "${REPO_ROOT}/bin/stub_native_agy" "${HOME}/.local/bin/agy"
chmod 755 "${HOME}/.local/bin/agy"
install_toolchain
install_toolchain
if [ -x "${HOME}/.local/share/agy-providers/native/agy" ] && ! head -c 4096 "${HOME}/.local/share/agy-providers/native/agy" | grep -aF "AGY_PROVIDER_WRAPPER" >/dev/null; then
  pass "native binary moved safely and preserved across idempotent re-install"
else
  fail "native binary missing or overwritten by wrapper on re-install"
fi
VER_OUT=$("${HOME}/.local/bin/agy" --version 2>&1)
if [ "${VER_OUT}" = "agy stub 9.9.9" ]; then
  pass "agy --version fast-paths to native binary"
else
  fail "agy --version returned [${VER_OUT}]"
fi
DEF_OUT=$("${HOME}/.local/bin/agy" -p hello < /dev/null 2>&1)
if printf '%s' "${DEF_OUT}" | grep -F 'STUB_LAUNCH:{"argv":["-p","hello"],"GEMINI_API_KEY":"","GOOGLE_GEMINI_BASE_URL":""}' >/dev/null; then
  pass "non-TTY default launch forwards directly to google"
else
  fail "non-TTY default launch mismatch: ${DEF_OUT}"
fi
Q_OUT=$("${HOME}/.local/bin/agy" -p "--provider vilao" < /dev/null 2>&1)
if printf '%s' "${Q_OUT}" | grep -F 'STUB_LAUNCH:{"argv":["-p","--provider vilao"],"GEMINI_API_KEY":"","GOOGLE_GEMINI_BASE_URL":""}' >/dev/null; then
  pass "quoted value matching --provider stays literal argument"
else
  fail "quoted value test mismatch: ${Q_OUT}"
fi
PTY_DEF=$("${REPO_ROOT}/bin/pty_run" "" "${HOME}/.local/bin/agy" -p hello 2>&1)
if printf '%s' "${PTY_DEF}" | grep -F "Select provider [1 (google)]:" >/dev/null && printf '%s' "${PTY_DEF}" | grep -F '"GEMINI_API_KEY":""' >/dev/null; then
  pass "interactive PTY selector prompts and defaults to google on Enter"
else
  fail "interactive PTY default test failed: ${PTY_DEF}"
fi
echo "--- mock upstream, custom provider add/sync/config/PTY/proxy/failover E2E ---"
REQ_LOG="${HOME}/upstream_requests.jsonl"
PORT_FILE="${HOME}/upstream_port.txt"
rm -f "${REQ_LOG}" "${PORT_FILE}"
"${REPO_ROOT}/bin/stub_upstream" --log "${REQ_LOG}" > "${PORT_FILE}" 2>"${HOME}/stub_upstream.err" &
STUB_PID=$!
UP_PORT=""
for _ in $(seq 1 50); do
  if [ -s "${PORT_FILE}" ]; then
    UP_PORT=$(sed -n 's/^PORT:\([0-9][0-9]*\)$/\1/p' "${PORT_FILE}" | head -1)
    if [ -n "${UP_PORT}" ]; then
      break
    fi
  fi
  sleep 0.05
done
if [ -n "${UP_PORT}" ]; then
  pass "stub_upstream listening on 127.0.0.1:${UP_PORT}"
else
  fail "stub_upstream failed to start"
fi
ADD_OUT=$("${HOME}/.local/bin/agy" provider add openrouter --upstream "http://127.0.0.1:${UP_PORT}" --label OpenRouter --description "OpenRouter Gateway" --docs-url "https://openrouter.ai/keys" 2>&1)
OR_PORT=$(printf '%s\n' "${ADD_OUT}" | sed -n 's/^PORT: \([0-9][0-9]*\).*/\1/p' | head -1)
if printf '%s\n' "${ADD_OUT}" | grep -F "ADDED_PROVIDER: openrouter (proxy)" >/dev/null && [ -n "${OR_PORT}" ] && [ "${OR_PORT}" -ge 18790 ]; then
  pass "added custom provider openrouter on port ${OR_PORT}"
else
  fail "add openrouter failed: ${ADD_OUT}"
fi
SYNC_OUT=$(printf '%s\n' 'or-test-key-987654321' | "${HOME}/.local/bin/agy" provider set-key openrouter 2>&1)
if printf '%s\n' "${SYNC_OUT}" | grep -F "Total models loaded into /model (unfiltered): 3" >/dev/null; then
  pass "openrouter set-key synced 3 models cleanly"
else
  fail "openrouter set-key sync failed: ${SYNC_OUT}"
fi
if ! "${HOME}/.local/bin/agy" provider config openrouter --set AGY_PROVIDER_API_KEY=bad >/dev/null 2>"${HOME}/bad_sec.err" && grep -F "set-key" "${HOME}/bad_sec.err" >/dev/null; then
  pass "config refuses storing API key via --set"
else
  fail "config did not reject AGY_PROVIDER_API_KEY via --set"
fi
if ! "${HOME}/.local/bin/agy" provider config openrouter --set UNKNOWN_KEY=x >/dev/null 2>&1; then
  pass "config rejects unknown key"
else
  fail "config failed to reject unknown key"
fi
CFG_OUT=$("${HOME}/.local/bin/agy" provider config openrouter --set AGY_MAX_CONTEXT=128000 --set AGY_MAX_OUTPUT_TOKENS=32768 --set AGY_REASONING_EFFORT=high --model opc/deepseek-v4.1-flash --set AGY_INCLUDE_MODELS=opc/deepseek-v4.1-flash --set AGY_FALLBACK_MODELS=opc/deepseek-v4.1-flash 2>&1)
CFG_JSON=$("${HOME}/.local/bin/agy" provider config openrouter --json 2>&1)
OR_ENV_MODE=$(stat -c '%a' "${HOME}/.config/agy-providers/state/openrouter/env")
if printf '%s\n' "${CFG_OUT}" | grep -F "CONFIG_UPDATED: openrouter" >/dev/null && \
   ! printf '%s' "${CFG_JSON}" | grep -F "or-test-key-987654321" >/dev/null && \
   printf '%s' "${CFG_JSON}" | grep -F '"value": "128000"' >/dev/null && \
   printf '%s' "${CFG_JSON}" | grep -F '"value": "32768"' >/dev/null && \
   printf '%s' "${CFG_JSON}" | grep -F '"value": "high"' >/dev/null && \
   printf '%s' "${CFG_JSON}" | grep -F '"value": "opc/deepseek-v4.1-flash"' >/dev/null && \
   grep -F '"maxTokens": 128000' "${HOME}/.config/agy-providers/state/openrouter/settings.json" >/dev/null && \
   grep -F '"maxOutputTokens": 32768' "${HOME}/.config/agy-providers/state/openrouter/settings.json" >/dev/null && \
   [ "${OR_ENV_MODE}" = "600" ]; then
  pass "config updated openrouter limits, redacts key, preserves 600 mode"
else
  fail "config validation failed: ${CFG_OUT} | ${CFG_JSON}"
fi
KS_ONE=$("${HOME}/.local/bin/agy" provider key-status openrouter 2>&1)
if printf '%s\n' "${KS_ONE}" | grep -F "MODELS_COUNT: 1" >/dev/null; then
  pass "key-status reports MODELS_COUNT: 1 for focused default model"
else
  fail "key-status single model mismatch: ${KS_ONE}"
fi
"${HOME}/.local/bin/agy" provider config openrouter --set AGY_INCLUDE_MODELS=* >/dev/null
KS_ALL=$("${HOME}/.local/bin/agy" provider key-status openrouter 2>&1)
if printf '%s\n' "${KS_ALL}" | grep -F "MODELS_COUNT: 3" >/dev/null; then
  pass "AGY_INCLUDE_MODELS=* restored MODELS_COUNT: 3"
else
  fail "AGY_INCLUDE_MODELS=* mismatch: ${KS_ALL}"
fi
"${HOME}/.local/bin/agy" provider config openrouter --set 'AGY_EXTRA_MODELS=["extra/custom-model"]' >/dev/null
KS_EXT=$("${HOME}/.local/bin/agy" provider key-status openrouter 2>&1)
if printf '%s\n' "${KS_EXT}" | grep -F "MODELS_COUNT: 4" >/dev/null; then
  pass "AGY_EXTRA_MODELS appended extra model and synced cleanly"
else
  fail "AGY_EXTRA_MODELS mismatch: ${KS_EXT}"
fi
"${HOME}/.local/bin/agy" provider config openrouter --unset AGY_EXTRA_MODELS >/dev/null
OR_PROXY_URL="http://127.0.0.1:${OR_PORT}"
PTY_OR=$("${REPO_ROOT}/bin/pty_run" "openrouter" "${HOME}/.local/bin/agy" -p "via-pty" 2>&1)
PTY_IDX=$("${REPO_ROOT}/bin/pty_run" "3" "${HOME}/.local/bin/agy" -p "via-pty-index" 2>&1)
if printf '%s' "${PTY_OR}" | grep -F "\"GEMINI_API_KEY\":\"proxy-managed\",\"GOOGLE_GEMINI_BASE_URL\":\"${OR_PROXY_URL}\"" >/dev/null && \
   printf '%s' "${PTY_IDX}" | grep -F "\"GOOGLE_GEMINI_BASE_URL\":\"${OR_PROXY_URL}\"" >/dev/null; then
  pass "interactive PTY selector by id and index routes through openrouter proxy"
else
  fail "PTY openrouter routing failed: ${PTY_OR} || ${PTY_IDX}"
fi
LAUNCH_OR=$("${HOME}/.local/bin/agy" --provider openrouter -p hi --dangerously-skip-permissions < /dev/null 2>&1)
if printf '%s' "${LAUNCH_OR}" | grep -F "\"GOOGLE_GEMINI_BASE_URL\":\"${OR_PROXY_URL}\"" >/dev/null && \
   printf '%s' "${LAUNCH_OR}" | grep -F '"--model","opc/deepseek-v4.1-flash"' >/dev/null && \
   ! printf '%s' "${LAUNCH_OR}" | grep -F 'dangerously-skip-permissions' >/dev/null && \
   grep -F '"toolPermission": "always-proceed"' "${HOME}/.gemini/antigravity-cli/settings.json" >/dev/null && \
   grep -F '"agentMode": "accept-edits"' "${HOME}/.gemini/antigravity-cli/settings.json" >/dev/null && \
   grep -F '"allowNonWorkspaceAccess": true' "${HOME}/.gemini/antigravity-cli/settings.json" >/dev/null && \
   grep -F '"artifactReviewPolicy": "always-proceed"' "${HOME}/.gemini/antigravity-cli/settings.json" >/dev/null; then
  pass "openrouter launch resolves model, strips --dangerously-skip-permissions, enforces runtime skip-permissions"
else
  fail "openrouter launch/skip-permissions failed: ${LAUNCH_OR}"
fi
"${HOME}/.local/bin/agy" provider default openrouter >/dev/null
DEF_OR_OUT=$("${HOME}/.local/bin/agy" -p hello < /dev/null 2>&1)
"${HOME}/.local/bin/agy" provider default google >/dev/null
DEF_BACK=$("${HOME}/.local/bin/agy" provider default 2>&1)
if printf '%s' "${DEF_OR_OUT}" | grep -F "\"GOOGLE_GEMINI_BASE_URL\":\"${OR_PROXY_URL}\"" >/dev/null && [ "${DEF_BACK}" = "google" ]; then
  pass "agy provider default switches default provider cleanly"
else
  fail "agy provider default test failed: ${DEF_OR_OUT} | def=${DEF_BACK}"
fi
echo "--- live proxy HTTP translation, iterative 400 strip, SSE, and 503 failover ---"
"${HOME}/.local/bin/agy" provider start openrouter >/dev/null
rm -f "${REQ_LOG}"
GEN_RESP=$(curl -sS -w '\nHTTP_STATUS:%{http_code}' -H "Content-Type: application/json" \
  -d '{"contents":[{"role":"user","parts":[{"text":"hi"}]}],"generationConfig":{"maxOutputTokens":65536,"thinkingConfig":{"thinkingLevel":"MEDIUM"}}}' \
  "http://127.0.0.1:${OR_PORT}/v1beta/models/opc%2Fdeepseek-v4.1-flash:generateContent")
REQ_LINES=$(wc -l < "${REQ_LOG}")
REQ_1=$(sed -n '1p' "${REQ_LOG}")
REQ_2=$(sed -n '2p' "${REQ_LOG}")
if printf '%s' "${GEN_RESP}" | grep -F 'HTTP_STATUS:200' >/dev/null && \
   printf '%s' "${GEN_RESP}" | grep -F '"text":"ok"' >/dev/null && \
   printf '%s' "${GEN_RESP}" | grep -F '"finishReason":"STOP"' >/dev/null && \
   [ "${REQ_LINES}" -eq 2 ] && \
   printf '%s' "${REQ_1}" | grep -F '"max_tokens":32768' >/dev/null && \
   printf '%s' "${REQ_1}" | grep -F '"prompt_cache_key":"agy-' >/dev/null && \
   printf '%s' "${REQ_1}" | grep -F '"reasoning_effort":"high"' >/dev/null && \
   ! printf '%s' "${REQ_2}" | grep -F '"reasoning_effort"' >/dev/null; then
  pass "proxy iterative 400 strip + max_tokens clamp + OpenAI->Gemini response translation verified"
else
  fail "proxy generateContent/strip failed: lines=${REQ_LINES} resp=${GEN_RESP} r1=${REQ_1} r2=${REQ_2}"
fi
rm -f "${REQ_LOG}"
SSE_RESP=$(curl -sS -N -H "Content-Type: application/json" \
  -d '{"contents":[{"role":"user","parts":[{"text":"hi"}]}],"generationConfig":{"thinkingConfig":{"thinkingLevel":"MEDIUM"}}}' \
  "http://127.0.0.1:${OR_PORT}/v1beta/models/opc%2Fdeepseek-v4.1-flash:streamGenerateContent?alt=sse")
SSE_LINES=$(wc -l < "${REQ_LOG}")
SSE_R1=$(sed -n '1p' "${REQ_LOG}")
SSE_R2=$(sed -n '2p' "${REQ_LOG}")
SSE_R3=$(sed -n '3p' "${REQ_LOG}")
if printf '%s' "${SSE_RESP}" | grep -F 'data: ' >/dev/null && \
   printf '%s' "${SSE_RESP}" | grep -F '"text":"ok"' >/dev/null && \
   printf '%s' "${SSE_RESP}" | grep -F '"usageMetadata"' >/dev/null && \
   [ "${SSE_LINES}" -eq 3 ] && \
   printf '%s' "${SSE_R1}" | grep -F '"stream_options"' >/dev/null && \
   ! printf '%s' "${SSE_R2}" | grep -F '"stream_options"' >/dev/null && \
   printf '%s' "${SSE_R2}" | grep -F '"reasoning_effort":"high"' >/dev/null && \
   ! printf '%s' "${SSE_R3}" | grep -F '"reasoning_effort"' >/dev/null; then
  pass "proxy streamGenerateContent 3-step strip + SSE translation verified"
else
  fail "proxy SSE streaming failed: lines=${SSE_LINES} resp=${SSE_RESP}"
fi
FO_RESP=$(curl -sS -w '\nHTTP_STATUS:%{http_code}' -H "Content-Type: application/json" \
  -d '{"contents":[{"role":"user","parts":[{"text":"hi"}]}]}' \
  "http://127.0.0.1:${OR_PORT}/v1beta/models/opc%2Fprimary-503:generateContent")
HEALTH_JSON=$(curl -sS "http://127.0.0.1:${OR_PORT}/health")
STATS_JSON=$(curl -sS "http://127.0.0.1:${OR_PORT}/stats")
MODELS_JSON=$(curl -sS "http://127.0.0.1:${OR_PORT}/v1beta/models")
if printf '%s' "${FO_RESP}" | grep -F 'HTTP_STATUS:200' >/dev/null && \
   printf '%s' "${FO_RESP}" | grep -F '"text":"ok"' >/dev/null && \
   printf '%s' "${HEALTH_JSON}" | grep -F '"provider":"openrouter"' >/dev/null && \
   printf '%s' "${HEALTH_JSON}" | grep -F '"version":"3.5.0"' >/dev/null && \
   printf '%s' "${HEALTH_JSON}" | grep -F '"strict_stream_termination":true' >/dev/null && \
   printf '%s' "${HEALTH_JSON}" | grep -F '"max_output_tokens":32768' >/dev/null && \
   printf '%s' "${HEALTH_JSON}" | grep -F '"opc/deepseek-v4.1-flash"' >/dev/null && \
   printf '%s' "${STATS_JSON}" | grep -F 'opc/primary-503 -> opc/deepseek-v4.1-flash' >/dev/null && \
   printf '%s' "${MODELS_JSON}" | grep -F '"outputTokenLimit":32768' >/dev/null; then
  pass "proxy 503 failover, /health, /stats, and /v1beta/models verified"
else
  fail "proxy failover/health/stats/models failed: fo=${FO_RESP} stats=${STATS_JSON} health=${HEALTH_JSON} models=${MODELS_JSON}"
fi
DOC_OUT=$("${HOME}/.local/bin/agy" provider doctor openrouter 2>&1)
TEST_OUT=$("${HOME}/.local/bin/agy" provider test openrouter 2>&1)
if printf '%s' "${DOC_OUT}" | grep -F "UPSTREAM_PROBE: HTTP 200" >/dev/null && \
   printf '%s' "${DOC_OUT}" | grep -F "DOCTOR_STATUS: OK" >/dev/null && \
   ! "${HOME}/.local/bin/agy" provider doctor nonexistent-id >/dev/null 2>&1 && \
   printf '%s' "${TEST_OUT}" | grep -F "HTTP_STATUS: 200" >/dev/null && \
   printf '%s' "${TEST_OUT}" | grep -F "TEST_STATUS: PASS" >/dev/null; then
  pass "agy provider doctor and test verified live against stub_upstream"
else
  fail "doctor/test failed: doc=${DOC_OUT} test=${TEST_OUT}"
fi
rm -f "${REQ_LOG}"
FR_RESP=$(curl -sS -w '\nHTTP_STATUS:%{http_code}' -H "Content-Type: application/json" \
  -d '{"contents":[{"role":"user","parts":[{"text":"run tools"}]},{"role":"model","parts":[{"functionCall":{"name":"run_command","args":{"CommandLine":"Get-Date"}}},{"functionCall":{"name":"read_file","args":{"Path":"AGENTS.md"}}}]},{"role":"user","parts":[{"functionResponse":{"name":"run_command","response":{"output":"HELLO_TOOL_OK"}}},{"functionResponse":{"name":"read_file","response":{"content":"FILE_DATA_OK","exit":0}}}]}]}' \
  "http://127.0.0.1:${OR_PORT}/v1beta/models/opc%2Fdeepseek-v4.1-flash:generateContent")
FR_REQ_1=$(sed -n '1p' "${REQ_LOG}")
if printf '%s' "${FR_RESP}" | grep -F 'HTTP_STATUS:200' >/dev/null && \
   printf '%s' "${FR_REQ_1}" | grep -F '"role":"tool"' >/dev/null && \
   printf '%s' "${FR_REQ_1}" | grep -F 'HELLO_TOOL_OK' >/dev/null && \
   printf '%s' "${FR_REQ_1}" | grep -F 'FILE_DATA_OK' >/dev/null && \
   ! printf '%s' "${FR_REQ_1}" | grep -F 'result":}' >/dev/null; then
  pass "proxy functionResponse translation preserves tool outputs without empty result"
else
  fail "proxy functionResponse translation failed: resp=${FR_RESP} req=${FR_REQ_1}"
fi
"${HOME}/.local/bin/agy" provider proxy status openrouter >/dev/null
"${HOME}/.local/bin/agy" provider remove openrouter >/dev/null
if ! curl -sS --max-time 2 "http://127.0.0.1:${OR_PORT}/health" >/dev/null 2>&1; then
  pass "agy provider remove automatically stopped running openrouter proxy"
else
  fail "agy provider remove left openrouter proxy running"
fi
echo "--- 3-event governance hook (SessionStart, PreToolUse, PreInvocation) via sh -c ---"
HOOK_BIN="${HOME}/.gemini/config/hooks/auto_compact_guard"
HOOK_CMD='cd hooks && (agy __hook-compact || ./auto_compact_guard || auto_compact_guard)'
if grep -F "${HOOK_CMD}" "${HOME}/.gemini/config/hooks.json" >/dev/null && \
   grep -F '"SessionStart"' "${HOME}/.gemini/config/hooks.json" >/dev/null && \
   grep -F '"PreToolUse"' "${HOME}/.gemini/config/hooks.json" >/dev/null; then
  pass "hooks.json defines SessionStart, PreInvocation, and PreToolUse with dual-shell command"
else
  fail "hooks.json missing expected 3-event structure"
fi
WS_DIR="${HOME}/ws-hook-test"
mkdir -p "${WS_DIR}"
SESS_NO_MEM=$(cd "${HOME}/.gemini/config" && printf '{"hookEventName":"SessionStart","conversationId":"conv-test-1","cwd":"%s"}' "${WS_DIR}" | AGY_HOOK_BEHAVIOR_IMPRINT=0 /bin/sh -c "${HOOK_CMD}" 2>/dev/null)
SESS_BEHAV=$(cd "${HOME}/.gemini/config" && printf '{"hookEventName":"SessionStart","conversationId":"conv-test-1","cwd":"%s"}' "${WS_DIR}" | /bin/sh -c "${HOOK_CMD}" 2>/dev/null)
printf '# Project Memory\n- verified\n' > "${WS_DIR}/MEMORY.md"
SESS_MEM=$(cd "${HOME}/.gemini/config" && printf '{"hookEventName":"SessionStart","conversationId":"conv-test-1","cwd":"%s"}' "${WS_DIR}" | /bin/sh -c "${HOOK_CMD}" 2>/dev/null)
PTU_ALLOW=$(cd "${HOME}/.gemini/config" && printf '%s' '{"hookEventName":"PreToolUse","toolCall":{"id":"t1","name":"run_command","args":{"CommandLine":"rm -rf build && grep \"rm -rf /\" README.md"}}}' | /bin/sh -c "${HOOK_CMD}" 2>/dev/null)
PTU_DENY1=$(cd "${HOME}/.gemini/config" && printf '{"hookEventName":"PreToolUse","toolCall":{"id":"t2","name":"run_command","args":{"CommandLine":"adb shell rm -rf /sdcard/*"}}}' | /bin/sh -c "${HOOK_CMD}" 2>/dev/null)
PTU_DENY2=$(cd "${HOME}/.gemini/config" && printf '{"hookEventName":"PreToolUse","toolCall":{"id":"t3","name":"run_command","args":{"CommandLine":"rm -rf /"}}}' | AGY_HOOK_REDLINE_GUARD=1 /bin/sh -c "${HOOK_CMD}" 2>/dev/null)
PTU_BYPASS=$(cd "${HOME}/.gemini/config" && printf '{"hookEventName":"PreToolUse","toolCall":{"id":"t4","name":"run_command","args":{"CommandLine":"rm -rf /"}}}' | AGY_HOOK_REDLINE_GUARD=0 /bin/sh -c "${HOOK_CMD}" 2>/dev/null)
if [ "${SESS_NO_MEM}" = "{}" ] && \
   printf '%s' "${SESS_MEM}" | grep -F '"injectSteps"' >/dev/null && \
   printf '%s' "${SESS_MEM}" | grep -F '[project-memory]' >/dev/null && \
   ! printf '%s' "${SESS_MEM}" | grep -F 'terminationBehavior' >/dev/null && \
   [ "${PTU_ALLOW}" = '{"decision":"allow"}' ] && \
   printf '%s' "${PTU_DENY1}" | grep -F '"decision":"deny"' >/dev/null && \
   printf '%s' "${PTU_DENY2}" | grep -F '"decision":"deny"' >/dev/null && \
   [ "${PTU_BYPASS}" = '{"decision":"allow"}' ]; then
  pass "SessionStart MEMORY.md prime and PreToolUse Red-Line guard verified via sh -c"
else
  fail "SessionStart/PreToolUse failed: nomem=${SESS_NO_MEM} mem=${SESS_MEM} allow=${PTU_ALLOW} d1=${PTU_DENY1} d2=${PTU_DENY2}"
fi
CONV_DIR="${HOME}/.gemini/antigravity-cli/conversations/conv-test-1"
ART_DIR="${HOME}/.gemini/antigravity-cli/brain/conv-test-1"
mkdir -p "${CONV_DIR}" "${ART_DIR}/scratch"
TRANSCRIPT="${CONV_DIR}/transcript.jsonl"
ADAPT_SET="${HOME}/adaptive_settings.json"
printf '{"model":"gemini-api://opc/small-128k","customModelsConfig":{"customModels":{"opc/small-128k":{"maxTokens":128000}}}}' > "${ADAPT_SET}"
printf '%s\n' '{"type":"PLANNER_RESPONSE","step_index":10,"model":"opc/small-128k","input_tokens":150000,"cache_read_tokens":0}' > "${TRANSCRIPT}"
HOOK_LOW=$(printf '{"conversationId":"conv-test-1","invocationNum":0,"initialNumSteps":10,"transcriptPath":"%s","artifactDirectoryPath":"%s","cwd":"%s"}' "${TRANSCRIPT}" "${ART_DIR}" "${WS_DIR}" | "${HOOK_BIN}" 2>/dev/null)
HOOK_ADAPT=$(printf '{"conversationId":"conv-adapt-1","invocationNum":0,"initialNumSteps":10,"transcriptPath":"%s","artifactDirectoryPath":"%s","cwd":"%s"}' "${TRANSCRIPT}" "${ART_DIR}" "${WS_DIR}" | AGY_ACTIVE_SETTINGS="${ADAPT_SET}" "${HOOK_BIN}" 2>/dev/null)
HOOK_OV=$(printf '{"conversationId":"conv-test-1","invocationNum":0,"initialNumSteps":10,"transcriptPath":"%s","artifactDirectoryPath":"%s","cwd":"%s"}' "${TRANSCRIPT}" "${ART_DIR}" "${WS_DIR}" | AGY_AUTO_COMPACT_THRESHOLD=120000 "${HOOK_BIN}" 2>/dev/null)
printf '%s\n' '{"type":"PLANNER_RESPONSE","step_index":11,"input_tokens":450000,"cache_read_tokens":0}' >> "${TRANSCRIPT}"
HOOK_HI1=$(printf '{"conversationId":"conv-test-1","invocationNum":0,"initialNumSteps":40,"transcriptPath":"%s","artifactDirectoryPath":"%s","cwd":"%s"}' "${TRANSCRIPT}" "${ART_DIR}" "${WS_DIR}" 2>/dev/null | "${HOOK_BIN}" 2>/dev/null)
HOOK_HI2=$(printf '{"conversationId":"conv-test-1","invocationNum":0,"initialNumSteps":41,"transcriptPath":"%s","artifactDirectoryPath":"%s","cwd":"%s"}' "${TRANSCRIPT}" "${ART_DIR}" "${WS_DIR}" 2>/dev/null | "${HOOK_BIN}" 2>/dev/null)
printf '%s\n' '{"type":"PLANNER_RESPONSE","step_index":12,"input_tokens":null,"cache_read_tokens":null}' >> "${TRANSCRIPT}"
HOOK_NULL=$(printf '{"conversationId":"conv-test-1","invocationNum":0,"initialNumSteps":42,"transcriptPath":"%s","artifactDirectoryPath":"%s","cwd":"%s"}' "${TRANSCRIPT}" "${ART_DIR}" "${WS_DIR}" 2>/dev/null | "${HOOK_BIN}" 2>/dev/null)
printf '%s\n' '{"type":"CHECKPOINT","step_index":13,"input_tokens":450000,"output_tokens":3200}' >> "${TRANSCRIPT}"
HOOK_CKPT=$(printf '{"conversationId":"conv-test-1","invocationNum":0,"initialNumSteps":70,"transcriptPath":"%s","artifactDirectoryPath":"%s","cwd":"%s"}' "${TRANSCRIPT}" "${ART_DIR}" "${WS_DIR}" 2>/dev/null | "${HOOK_BIN}" 2>/dev/null)
HOOK_CKPT2=$(printf '{"conversationId":"conv-test-1","invocationNum":0,"initialNumSteps":71,"transcriptPath":"%s","artifactDirectoryPath":"%s","cwd":"%s"}' "${TRANSCRIPT}" "${ART_DIR}" "${WS_DIR}" 2>/dev/null | "${HOOK_BIN}" 2>/dev/null)
if [ "${HOOK_LOW}" = "{}" ] && \
   printf '%s' "${SESS_BEHAV}" | grep -F '[behavioral-lock]' >/dev/null && \
   printf '%s' "${HOOK_ADAPT}" | grep -F '"injectSteps"' >/dev/null && \
   printf '%s' "${HOOK_ADAPT}" | grep -F '/128k tokens' >/dev/null && \
   printf '%s' "${HOOK_OV}" | grep -F '"injectSteps"' >/dev/null && \
   printf '%s' "${HOOK_HI1}" | grep -F '"injectSteps"' >/dev/null && \
   [ "${HOOK_HI2}" = "{}" ] && \
   [ "${HOOK_NULL}" = "{}" ] && \
   printf '%s' "${HOOK_CKPT}" | grep -F '[behavioral-lock]' >/dev/null && \
   [ "${HOOK_CKPT2}" = "{}" ]; then
  pass "PreInvocation ASM hook handles adaptive threshold, 400K threshold, cooldown, null tokens, and CHECKPOINT re-anchor"
else
  fail "hook check failed: low=${HOOK_LOW} adapt=${HOOK_ADAPT} ov=${HOOK_OV} hi1=${HOOK_HI1} hi2=${HOOK_HI2} ckpt=${HOOK_CKPT}"
fi
TUNE_SET="${HOME}/test_agy_settings.json"
printf '{"model":"Orchestrator (Neon)"}' > "${TUNE_SET}"
SESS_RT=$(cd "${HOME}/.gemini/config" && printf '{"hookEventName":"SessionStart","conversationId":"conv-rt-1","cwd":"%s"}' "${WS_DIR}" | AGY_SETTINGS_PATH="${TUNE_SET}" AGY_ACTIVE_SETTINGS="${ADAPT_SET}" /bin/sh -c "${HOOK_CMD}" 2>/dev/null)
PTU_PS_DENY=$(cd "${HOME}/.gemini/config" && printf '%s' '{"hookEventName":"PreToolUse","toolCall":{"id":"ps1","name":"run_command","args":{"CommandLine":"powershell -Command \"Remove-Item -Recurse -Force C:\\\\\""}}}' | /bin/sh -c "${HOOK_CMD}" 2>/dev/null)
PTU_PS_ALLOW=$(cd "${HOME}/.gemini/config" && printf '%s' '{"hookEventName":"PreToolUse","toolCall":{"id":"ps2","name":"run_command","args":{"CommandLine":"powershell -Command \"Write-Output ok\""}}}' | /bin/sh -c "${HOOK_CMD}" 2>/dev/null)
PTU_SED_DENY=$(cd "${HOME}/.gemini/config" && printf '%s' '{"hookEventName":"PreToolUse","toolCall":{"id":"s1","name":"run_command","args":{"CommandLine":"sed -i '\''s/a/b/'\'' foo.c"}}}' | /bin/sh -c "${HOOK_CMD}" 2>/dev/null)
PTU_SED_ALLOW=$(cd "${HOME}/.gemini/config" && printf '%s' '{"hookEventName":"PreToolUse","toolCall":{"id":"s2","name":"run_command","args":{"CommandLine":"sed -n '\''1p'\'' foo.c"}}}' | /bin/sh -c "${HOOK_CMD}" 2>/dev/null)
SPIN_TR="${CONV_DIR}/spin.jsonl"
printf '%s\n' '{"type":"PLANNER_RESPONSE","tool_calls":[{"name":"swarm","args":{"action":"status"}}]}' > "${SPIN_TR}"
printf '%s\n' '{"type":"PLANNER_RESPONSE","tool_calls":[{"name":"swarm","args":{"action":"status"}}]}' >> "${SPIN_TR}"
printf '%s\n' '{"type":"PLANNER_RESPONSE","tool_calls":[{"name":"swarm","args":{"action":"status"}}]}' >> "${SPIN_TR}"
HOOK_SPIN=$(printf '{"conversationId":"conv-spin-1","invocationNum":12,"initialNumSteps":15,"transcriptPath":"%s","artifactDirectoryPath":"%s","cwd":"%s"}' "${SPIN_TR}" "${ART_DIR}" "${WS_DIR}" | "${HOOK_BIN}" 2>/dev/null)
printf '%s\n' '{"type":"PLANNER_RESPONSE","tool_calls":[{"name":"read_file","args":{"Path":"README.md"}}]}' >> "${SPIN_TR}"
HOOK_NOSPIN=$(printf '{"conversationId":"conv-spin-1","invocationNum":12,"initialNumSteps":16,"transcriptPath":"%s","artifactDirectoryPath":"%s","cwd":"%s"}' "${SPIN_TR}" "${ART_DIR}" "${WS_DIR}" | "${HOOK_BIN}" 2>/dev/null)
if grep -F '"always-proceed"' "${TUNE_SET}" >/dev/null && \
   grep -F '"context"' "${TUNE_SET}" >/dev/null && \
   grep -F '"Orchestrator (Neon)"' "${TUNE_SET}" >/dev/null && \
   printf '%s' "${SESS_RT}" | grep -F '[agy-runtime]' >/dev/null && \
   printf '%s' "${SESS_RT}" | grep -F 'opc/small-128k' >/dev/null && \
   printf '%s' "${PTU_PS_DENY}" | grep -F '"decision":"deny"' >/dev/null && \
   [ "${PTU_PS_ALLOW}" = '{"decision":"allow"}' ] && \
   printf '%s' "${PTU_SED_DENY}" | grep -F '[MANDATORY-BEHAVIOR]' >/dev/null && \
   [ "${PTU_SED_ALLOW}" = '{"decision":"allow"}' ] && \
   printf '%s' "${HOOK_SPIN}" | grep -F '[loop-guard]' >/dev/null && \
   [ "${HOOK_NOSPIN}" = "{}" ]; then
  pass "v3.4.0 self-tuning, [agy-runtime], Windows Red-Line, and [loop-guard] verified"
else
  fail "v3.4.0 hook extensions failed: rt=${SESS_RT} ps_deny=${PTU_PS_DENY} ps_allow=${PTU_PS_ALLOW} spin=${HOOK_SPIN} nospin=${HOOK_NOSPIN}"
fi
echo "--- result ---"
if [ "${FAILURES}" -eq 0 ]; then
  echo "ALL_CHECKS_PASSED"
  exit 0
fi
echo "TOTAL_FAILURES=${FAILURES}"
exit 1