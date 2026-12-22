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
echo "--- step 2: install root rules and the global skill ---"
mkdir -p "${HOME}/.gemini/config/rules" "${HOME}/.gemini/config/skills/vilao-api"
cp "${HOME}/.config/ngdtin979-rule/AGENTS.md" "${HOME}/.gemini/AGENTS.md"
cp "${HOME}/.config/ngdtin979-rule/ANTIGRAVITY_SETUP.md" \
   "${HOME}/.config/ngdtin979-rule/AGY_VILAO_PROXY.md" \
   "${HOME}/.config/ngdtin979-rule/MEMORY_TEMPLATE.md" \
   "${HOME}/.gemini/config/rules/"
cp "${HOME}/.config/ngdtin979-rule/skills/vilao-api/SKILL.md" \
   "${HOME}/.gemini/config/skills/vilao-api/SKILL.md"
for INSTALLED in \
  "${HOME}/.gemini/AGENTS.md" \
  "${HOME}/.gemini/config/rules/ANTIGRAVITY_SETUP.md" \
  "${HOME}/.gemini/config/rules/AGY_VILAO_PROXY.md" \
  "${HOME}/.gemini/config/rules/MEMORY_TEMPLATE.md" \
  "${HOME}/.gemini/config/skills/vilao-api/SKILL.md" ; do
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
extra_models = filler.parse_extra_models(json.dumps([{"id": "bfly/gemini-3.8-flash", "context": 262144, "model_options": {"supports_tools": True}}]))
assert [item["id"] for item in extra_models] == ["bfly/gemini-3.8-flash"], extra_models
assert extra_models[0]["source"] == "extra"
assert filler.parse_extra_models("not json") == []
assert filler.parse_extra_models("[\"opc/only-an-id\"]")[0]["id"] == "opc/only-an-id"
extra_slug, extra_entry = filler.build_custom_model_entry(extra_models[0], 256000)
assert extra_slug == "bfly/gemini-3.8-flash"
assert extra_entry["modelName"] == "gemini-api://bfly/gemini-3.8-flash"
assert extra_entry["maxTokens"] == 256000
cache_file = os.path.join(home_dir, ".config", "agy-vilao-proxy", "models_cache.json")
mixed_catalog = [
    sample_item,
    {
        "id": "bfly/gemini-3.8-flash",
        "provider_prefix": "bfly",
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
if grep -q "AGY_VILAO_EXTRA_MODELS" "${REPO_ROOT}/scripts/agy-vilao.ps1" && ! grep -q "AGY_VILAO_FALLBACK_MODELS" "${REPO_ROOT}/scripts/agy-vilao.ps1"; then
  pass "agy-vilao.ps1 supports AGY_VILAO_EXTRA_MODELS without legacy fallback model vars"
else
  fail "agy-vilao.ps1 optional env vars are out of sync"
fi
STALE_REFS=$(grep -rnEi "agy-ckey|agy-4gauto|4gauto\.fun|fourgauto|ckey_api_key|agy_ckey_|agy_4gauto_|agy_vilao_ctl|proot-distro|termux\.properties|enforce-char-based-input|altscreenmode" \
  "${REPO_ROOT}/AGENTS.md" "${REPO_ROOT}/ANTIGRAVITY_SETUP.md" "${REPO_ROOT}/AGY_VILAO_PROXY.md" \
  "${REPO_ROOT}/BOOTSTRAP.md" "${REPO_ROOT}/MEMORY.md" "${REPO_ROOT}/MEMORY_TEMPLATE.md" \
  "${REPO_ROOT}/README.md" "${REPO_ROOT}/skills" "${REPO_ROOT}/scripts" \
  --exclude-dir="__pycache__" | wc -l || true)
if [ "${STALE_REFS}" -eq 0 ]; then
  pass "zero legacy provider or Termux/PRoot agy references across shipped files"
else
  fail "found ${STALE_REFS} stale legacy or Termux/PRoot agy references"
fi
BLANK_FAILURES=0
for CODE_FILE in \
  "${REPO_ROOT}/scripts/agy-vilao" \
  "${REPO_ROOT}/scripts/agy-vilao.ps1" \
  "${REPO_ROOT}/scripts/agy-vilao.cmd" \
  "${REPO_ROOT}/scripts/agy_vilao_proxy.py" \
  "${REPO_ROOT}/scripts/vilao_models_filler.py" \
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