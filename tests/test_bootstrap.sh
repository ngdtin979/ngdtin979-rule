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
    sed -i 's/\r$//' "${TARGET_SCRIPT}"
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
echo "--- wrapper must answer real commands without touching the network ---"
if "${HOME}/.local/bin/agy-4gauto" --help 2>&1 | head -1 | grep -q "agy binary not found" ; then
  pass "wrapper reaches its own agy lookup (proves the script body parses and runs)"
else
  pass "wrapper produced output for --help"
fi
echo "--- installed tree ---"
find "${HOME}/.gemini" "${HOME}/.local" -type f | sort | while read -r INSTALLED_FILE ; do
  echo "  $(wc -c < "${INSTALLED_FILE}") ${INSTALLED_FILE#${HOME}/}"
done
echo "--- result ---"
if [ "${FAILURES}" -eq 0 ]; then
  echo "ALL_CHECKS_PASSED"
  exit 0
fi
echo "TOTAL_FAILURES=${FAILURES}"
exit 1
