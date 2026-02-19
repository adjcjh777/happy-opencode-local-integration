# happy-opencode Usage Guide

This guide explains how to run the local integration workspace from a fresh shell, validate runtime readiness, and execute the core verification path.

## Scope

- Workspace: `happy-opencode-local-integration`
- Runtime path: `happy + opencode + oh-my-opencode` (local-first)
- Source of truth: `.integration/runbooks/*`, `.integration/harness/*`, `.sisyphus/evidence/final-qa/*`

## Prerequisites

Before running the workflow, make sure these commands are available:

```bash
command -v opencode
command -v npm
```

Notes:

- `bootstrap-runtime.sh` can auto-install `happy-coder` with npm when `happy` is missing.
- OpenCode config uses `model` + `small_model` keys in current schema.

## 1) Bootstrap Runtime (recommended entrypoint)

From repository root:

```bash
bash scripts/bootstrap-runtime.sh
```

What this does:

1. verifies `opencode` exists
2. installs `happy-coder` if `happy` is missing
3. restores `opencode.json` from `.integration/profiles/opencode.baseline.jsonc`
4. restores `.opencode/oh-my-opencode.jsonc` with safe gate defaults
5. runs quick probes (`which`, file checks, `opencode mcp ls`)

Expected minimal output markers:

- `[bootstrap] opencode version: ...`
- `[bootstrap] happy version: ...`
- `[bootstrap] opencode.json present`
- `[bootstrap] gate config present`

## 2) Runtime Health Check

Run:

```bash
bash scripts/check-runtime.sh
```

Current pass criteria in script:

- `opencode` available
- `happy` available
- root `opencode.json` exists
- `.opencode/oh-my-opencode.jsonc` exists
- `opencode models` succeeds
- `opencode mcp ls` succeeds
- `happy auth status` succeeds

If failures exist, re-run bootstrap and resolve auth/MCP setup.

## 3) Auth and MCP Baseline Setup

`happy` auth (interactive terminal required):

```bash
happy auth status
happy auth
```

Configure at least one MCP server baseline:

```bash
opencode mcp add
opencode mcp ls
```

If MCP is not configured, OpenCode may still work, but plugin visibility remains partial (`No MCP servers configured`).

## 4) Baseline Runtime Validation

Follow baseline preflight runbook:

```bash
which happy && happy --version
which opencode && type -a opencode && opencode --version
happy auth status
opencode models
happy acp opencode --verbose
```

Reference: `.integration/runbooks/baseline-preflight.md`

## 5) Core Integration Validation

### ACP smoke path

Reference: `.integration/harness/acp-smoke.md`

Core probes:

```bash
happy acp opencode --verbose
echo '{"jsonrpc":"2.0","id":99,"method":"invalid.method","params":{}}' | opencode acp --cwd "$PWD"
```

### Plugin capability path

Reference: `.integration/harness/plugin-capabilities.md`

Core probes:

```bash
opencode agent --help
opencode mcp ls
grep -n 'disabled_hooks\|tmux\|plugin_load_timeout_ms' .integration/profiles/opencode.omo-core.jsonc
```

### Drift and rollback path

References:

- `.integration/harness/config-drift.md`
- `.integration/runbooks/incident-triage.md`
- `.integration/runbooks/rollback-automation.md`

## 6) Troubleshooting

### A. `happy: command not found`

- This corresponds to the blocker label `missing happy` in final QA context.
- Run `bash scripts/bootstrap-runtime.sh`
- Verify with `which happy && happy --version`

### B. `No MCP servers configured`

- Run `opencode mcp add`
- Recheck with `opencode mcp ls`

### C. `Unrecognized key` in `opencode.json`

- Restore baseline profile:

```bash
cp .integration/profiles/opencode.baseline.jsonc opencode.json
```

- Confirm keys are schema-valid (`model`, `small_model`, not `small`).

### E. Rollback probe cannot find root config

- This corresponds to blocker label `missing root opencode.json`.
- Restore root config from baseline:

```bash
cp .integration/profiles/opencode.baseline.jsonc opencode.json
test -f opencode.json && echo ROOT_CONFIG_OK
```

### D. Non-interactive auth shell issues

- Run `happy auth` in an interactive terminal session (TTY).

## 7) Blocker Truth Policy

Do not overstate status.

- If runtime still reports blockers, keep them explicit in reports and evidence.
- Use `.integration/reports/go-no-go.md` as release decision reference.
- Keep `final-qa/status.json` consistent with actual rerun results.

## 8) Required Files Checklist

Runtime files:

- `opencode.json`
- `.opencode/oh-my-opencode.jsonc`

Core docs/runbooks:

- `.integration/runbooks/baseline-preflight.md`
- `.integration/harness/acp-smoke.md`
- `.integration/harness/plugin-capabilities.md`
- `.integration/runbooks/rollback-automation.md`
