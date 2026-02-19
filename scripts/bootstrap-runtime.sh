#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

cd "${REPO_ROOT}"

echo "[bootstrap] repo root: ${REPO_ROOT}"

if ! command -v opencode >/dev/null 2>&1; then
  echo "[bootstrap][error] opencode is not installed or not in PATH"
  echo "[bootstrap][hint] install opencode first: https://opencode.ai/docs/"
  exit 1
fi

if ! command -v happy >/dev/null 2>&1; then
  echo "[bootstrap] happy not found in PATH; installing happy-coder with npm"
  if ! command -v npm >/dev/null 2>&1; then
    echo "[bootstrap][error] npm is required to install happy-coder"
    exit 1
  fi
  npm install -g happy-coder
fi

echo "[bootstrap] opencode version: $(opencode --version)"

happy_version_out="$(mktemp)"
happy_version_err="$(mktemp)"
if timeout 10s happy --version >"${happy_version_out}" 2>"${happy_version_err}"; then
  first_line=""
  if IFS= read -r first_line <"${happy_version_out}"; then
    echo "[bootstrap] happy version: ${first_line}"
  else
    echo "[bootstrap] happy version: <empty output>"
  fi
else
  echo "[bootstrap][warn] unable to read happy version cleanly in non-interactive shell"
  if [ -s "${happy_version_err}" ]; then
    echo "[bootstrap][warn] happy stderr (first lines):"
    count=0
    while IFS= read -r line; do
      echo "  ${line}"
      count=$((count + 1))
      if [ "${count}" -ge 5 ]; then
        break
      fi
    done <"${happy_version_err}"
  fi
fi
rm -f "${happy_version_out}" "${happy_version_err}"

mkdir -p ".integration/profiles/.backup"
if [ -f "opencode.json" ]; then
  cp "opencode.json" ".integration/profiles/.backup/opencode.json.before-bootstrap"
  echo "[bootstrap] backed up existing opencode.json"
fi

cp ".integration/profiles/opencode.baseline.jsonc" "opencode.json"
echo "[bootstrap] restored root opencode.json from baseline profile"

mkdir -p ".opencode"
cat > ".opencode/oh-my-opencode.jsonc" <<'JSONC'
{
  "disabled_hooks": ["directory-agents-injector", "agent-usage-reminder"],
  "tmux": {
    "enabled": false
  },
  "experimental": {
    "plugin_load_timeout_ms": 10000
  }
}
JSONC

echo "[bootstrap] restored .opencode/oh-my-opencode.jsonc gate defaults"

echo "[bootstrap] quick probes"
which happy
which opencode
test -f opencode.json && echo "[bootstrap] opencode.json present"
test -f .opencode/oh-my-opencode.jsonc && echo "[bootstrap] gate config present"

echo "[bootstrap] mcp visibility"
if ! opencode mcp ls; then
  echo "[bootstrap][warn] opencode mcp ls failed; check opencode.json schema and auth/provider setup"
fi

echo ""
echo "[bootstrap][next] finish runtime setup manually:"
echo "  1) happy auth status"
echo "  2) if needed: happy auth"
echo "  3) configure MCP baseline: opencode mcp add"
echo "  4) run health check: bash scripts/check-runtime.sh"
