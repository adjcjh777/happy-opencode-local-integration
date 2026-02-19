#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

cd "${REPO_ROOT}"

FAILURES=0

check_cmd() {
  local name="$1"
  local cmd="$2"
  local out_file
  local err_file

  out_file="$(mktemp)"
  err_file="$(mktemp)"

  if bash -lc "${cmd}" >"${out_file}" 2>"${err_file}"; then
    echo "[check][pass] ${name}"
  else
    echo "[check][fail] ${name}"
    echo "  command: ${cmd}"
    if [ -s "${err_file}" ]; then
      echo "  stderr:"
      while IFS= read -r line; do
        echo "    ${line}"
      done <"${err_file}"
    fi
    FAILURES=$((FAILURES + 1))
  fi

  rm -f "${out_file}" "${err_file}"
}

check_cmd "opencode available" "command -v opencode"
check_cmd "happy available" "command -v happy"
check_cmd "root opencode.json exists" "test -f opencode.json"
check_cmd "omo gate config exists" "test -f .opencode/oh-my-opencode.jsonc"
check_cmd "opencode models" "opencode models"
check_cmd "opencode mcp ls" "opencode mcp ls"
check_cmd "happy auth status" "happy auth status"

if [ "${FAILURES}" -eq 0 ]; then
  echo "[check][summary] all runtime checks passed"
  exit 0
fi

echo "[check][summary] ${FAILURES} check(s) failed"
echo "[check][hint] run: bash scripts/bootstrap-runtime.sh"
exit 1
