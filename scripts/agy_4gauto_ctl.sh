#!/usr/bin/env sh
set -eu
ACTION="${1:-help}"
if [ "$#" -gt 0 ]; then
  shift
fi
if command -v agy-4gauto >/dev/null 2>&1; then
  exec agy-4gauto "${ACTION}" "$@"
fi
if [ -x "${HOME}/.local/bin/agy-4gauto" ]; then
  exec "${HOME}/.local/bin/agy-4gauto" "${ACTION}" "$@"
fi
if [ -x "/root/.local/bin/agy-4gauto" ]; then
  exec /root/.local/bin/agy-4gauto "${ACTION}" "$@"
fi
if command -v proot-distro >/dev/null 2>&1; then
  exec proot-distro login ubuntu --work-dir "$(pwd)" --env "LANG=C.UTF-8" --env "LC_ALL=C.UTF-8" -- /root/.local/bin/agy-4gauto "${ACTION}" "$@"
fi
echo "ERROR: Neither agy-4gauto nor proot-distro was found." >&2
exit 1