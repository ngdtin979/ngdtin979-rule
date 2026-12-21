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
  "${REPO_ROOT}/AGY_4GAUTO_PROXY.md" \
  "${REPO_ROOT}/MEMORY_TEMPLATE.md" \
  "${REPO_ROOT}/skills/4gauto-api/SKILL.md" \
  "${REPO_ROOT}/scripts/agy-4gauto" \
  "${REPO_ROOT}/scripts/agy-4gauto.ps1" \
  "${REPO_ROOT}/scripts/agy-4gauto.cmd" \
  "${REPO_ROOT}/scripts/agy_4gauto_proxy.py" \
  "${REPO_ROOT}/scripts/fourgauto_models_filler.py" \
  "${REPO_ROOT}/scripts/agy_4gauto_ctl.sh" ; do
  if [ -f "${REQUIRED_FILE}" ]; then
    pass "preflight source exists $(basename "${REQUIRED_FILE}")"
  else
    fail "preflight source missing ${REQUIRED_FILE}"
  fi
done
echo "--- step 2: install root rules and the global skill ---"
mkdir -p "${HOME}/.gemini/config/rules" "${HOME}/.gemini/config/skills/4gauto-api"
cp "${HOME}/.config/ngdtin979-rule/AGENTS.md" "${HOME}/.gemini/AGENTS.md"
cp "${HOME}/.config/ngdtin979-rule/ANTIGRAVITY_SETUP.md" \
   "${HOME}/.config/ngdtin979-rule/AGY_4GAUTO_PROXY.md" \
   "${HOME}/.config/ngdtin979-rule/MEMORY_TEMPLATE.md" \
   "${HOME}/.gemini/config/rules/"
cp "${HOME}/.config/ngdtin979-rule/skills/4gauto-api/SKILL.md" \
   "${HOME}/.gemini/config/skills/4gauto-api/SKILL.md"
for INSTALLED in \
  "${HOME}/.gemini/AGENTS.md" \
  "${HOME}/.gemini/config/rules/ANTIGRAVITY_SETUP.md" \
  "${HOME}/.gemini/config/rules/AGY_4GAUTO_PROXY.md" \
  "${HOME}/.gemini/config/rules/MEMORY_TEMPLATE.md" \
  "${HOME}/.gemini/config/skills/4gauto-api/SKILL.md" ; do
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
mkdir -p "${HOME}/.local/share/agy-4gauto-proxy" "${HOME}/.local/bin"
cp "${HOME}/.config/ngdtin979-rule/scripts/fourgauto_models_filler.py" \
   "${HOME}/.local/share/agy-4gauto-proxy/fourgauto_models_filler.py"
cp "${HOME}/.config/ngdtin979-rule/scripts/agy_4gauto_proxy.py" \
   "${HOME}/.local/share/agy-4gauto-proxy/agy_4gauto_proxy.py"
cp "${HOME}/.config/ngdtin979-rule/scripts/agy-4gauto" "${HOME}/.local/bin/agy-4gauto"
for TARGET_SCRIPT in "${HOME}/.local/bin/agy-4gauto" ; do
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
chmod 755 "${HOME}/.local/bin/agy-4gauto"
INSTALLED_MODE=$(ls -l "${HOME}/.local/bin/agy-4gauto" | cut -c1-10)
if [ "${INSTALLED_MODE}" = "-rwxr-xr-x" ]; then
  pass "installed wrapper kept its executable bit after normalisation (${INSTALLED_MODE})"
else
  fail "installed wrapper mode is ${INSTALLED_MODE}, expected -rwxr-xr-x"
fi
echo "--- the wrapper must reach its own help text, which is a real assertion ---"
HELP_OUTPUT=$("${HOME}/.local/bin/agy-4gauto" help 2>&1 || true)
if printf '%s' "${HELP_OUTPUT}" | grep -q "Usage: agy-4gauto"; then
  pass "agy-4gauto help prints the documented usage banner"
else
  fail "agy-4gauto help did not print the usage banner, got: ${HELP_OUTPUT}"
fi
if printf '%s' "${HELP_OUTPUT}" | grep -q "clear-key"; then
  pass "agy-4gauto help lists the clear-key subcommand"
else
  fail "agy-4gauto help does not list clear-key"
fi
echo "--- help and key-status must work even with no agy binary on the machine ---"
if printf '%s' "${HELP_OUTPUT}" | grep -q "agy binary not found"; then
  fail "agy-4gauto help demanded the agy binary before printing usage"
else
  pass "agy-4gauto help does not require the agy binary"
fi
echo "--- key-status must be the falsifiable sync gate, not a model line count ---"
mkdir -p "${HOME}/.config/agy-4gauto-proxy"
printf '%s\n' '{"model":"claude-fable-5-2","customModelsConfig":{"customModels":{"claude-fable-5-2":{"label":"claude-fable-5-2","modelName":"gemini-api://claude-fable-5-2"},"claude-opus-5-5":{"label":"claude-opus-5-5","modelName":"gemini-api://claude-opus-5-5"}}}}' > "${HOME}/.config/agy-4gauto-proxy/settings.json"
KEY_STATUS_OUTPUT=$("${HOME}/.local/bin/agy-4gauto" key-status 2>&1 || true)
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
echo "--- regression guard: model listing includes agy builtins, so it cannot gate sync ---"
if grep -q "gemini-4-neon" "${REPO_ROOT}/scripts/agy-4gauto" ; then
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
      while (match(line, /agy-4gauto[ \t]+[a-z][a-z-]*/)) {
        token = substr(line, RSTART, RLENGTH)
        sub(/agy-4gauto[ \t]+/, "", token)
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
  pass "every step that runs agy-4gauto in bash also gives the same command for Windows"
else
  fail "agy-4gauto command(s) documented in bash with no Windows form in that same step:"
  printf '%s\n' "${UNPAIRED_COMMANDS}" | while read -r UNPAIRED_LINE ; do
    echo "  ${UNPAIRED_LINE}" >&2
  done
fi
if grep -q 'agy-4gauto\.cmd' "${REPO_ROOT}/BOOTSTRAP.md" ; then
  pass "BOOTSTRAP.md names the Windows entry point agy-4gauto.cmd"
else
  fail "BOOTSTRAP.md never names agy-4gauto.cmd, so a Windows user has no runnable command"
fi
if grep -qi 'exit 127' "${REPO_ROOT}/BOOTSTRAP.md" ; then
  pass "BOOTSTRAP.md records the measured 127 failure that the Windows form prevents"
else
  fail "BOOTSTRAP.md does not record the measured failure mode"
fi
echo "--- result ---"
if [ "${FAILURES}" -eq 0 ]; then
  echo "ALL_CHECKS_PASSED"
  exit 0
fi
echo "TOTAL_FAILURES=${FAILURES}"
exit 1
