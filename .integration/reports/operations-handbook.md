# Operations Handbook (Task 14)

## Scope and operator objective

- Execution root: `happy-opencode-local-integration`.
- This handbook consolidates profiles, runbooks, harnesses, dry-run outcomes, and evidence for day-to-day operators.
- Advanced tmux capability remains optional and non-blocking for MVP operation.

## Install and bootstrap flow

1. Activate baseline profile using `.integration/profiles/README.md` (`activate` / `rollback` / `restore` flow from Task 3 evidence).
2. Run baseline readiness checks in `.integration/runbooks/baseline-preflight.md` before any plugin gate checks.
3. Treat plugin core and optional advanced checks as staged overlays on top of baseline, not installation prerequisites.
4. Preserve plugin-free baseline as recovery target for all rollback actions.

## Operating modes

| Mode | Primary profile/runbook | Required checks | Current disposition |
| --- | --- | --- | --- |
| Baseline (plugin-free) | `.integration/profiles/opencode.baseline.jsonc`, `.integration/runbooks/baseline-preflight.md` | `opencode --version`, `opencode models`, `happy acp opencode --verbose` | blocked (missing `happy` binary in runtime) |
| Plugin core | `.integration/profiles/opencode.omo-core.jsonc`, `.integration/harness/plugin-capabilities.md` | `opencode agent --help`, gate key grep, `opencode mcp ls` | partial/deferred (`No MCP servers configured`) |
| Optional advanced | `.integration/harness/tmux-optional.md` | inside-tmux + `--port` prerequisites | deferred (optional, not MVP-blocking) |

## Daily operator flow

1. Run baseline preflight and verify PATH/binary sanity from `.integration/runbooks/baseline-preflight.md`.
2. Run ACP smoke checks from `.integration/harness/acp-smoke.md`.
3. Run plugin core capability checks from `.integration/harness/plugin-capabilities.md`.
4. Run drift checks from `.integration/harness/config-drift.md` before and after any gate change.
5. If incidents occur, route through `.integration/runbooks/incident-triage.md` then execute `.integration/runbooks/rollback-automation.md`.

## Diagnose and known realities (preserved from Task 13)

- Blocker: `happy` binary missing (`command not found`), so happy-mediated ACP startup remains blocked until binary installation is restored.
- Deferred: MCP server registry is empty (`No MCP servers configured`), so LSP/AST visibility checks remain deferred/partial.
- Blocker: one rollback verification probe expects root `opencode.json`; current local state can return file-not-found in that probe.
- These three realities are carry-forward constraints from Task 13 dry-run and failed-gate rollback evidence, not documentation defects.

## Rollback

- Mandatory rollback router and automation are defined in `.integration/runbooks/incident-triage.md` and `.integration/runbooks/rollback-automation.md`.
- Enforced rollback order: snapshot -> rollback -> verification.
- Rollback SLA target is documented as `<= 15 minutes` in rollback automation, with explicit terminal verification criteria.

## ACP limitation

- ACP parity must not require unsupported slash-command parity (for example `/undo` and `/redo`).
- Runtime validation should treat unsupported ACP methods as controlled negative cases when structured `-32601` responses are returned.
- Until `happy` is restored, ACP validation can run with direct `opencode acp --cwd "$PWD"` fallback probes.

## Fallback

- Fallback 1: if `happy` is unavailable, use direct OpenCode ACP probes and record blocked status for happy-mediated steps.
- Fallback 2: if MCP servers are not configured, keep core gate focused on command health and profile gate integrity; defer LSP/AST checks.
- Fallback 3: if tmux prerequisites are not met, keep `tmux.enabled=false` and continue MVP path via non-tmux baseline flow.

## Evidence index for operations

- Dry-run summary: `.integration/reports/dry-run-results.md`
- Core evidence references:
  - `.sisyphus/evidence/task-13-dry-run-matrix.log`
  - `.sisyphus/evidence/task-13-failed-gate-rollback.log`
  - `.sisyphus/evidence/task-8-acp-happy-path.log`
  - `.sisyphus/evidence/task-9-plugin-core-check.log`
  - `.sisyphus/evidence/task-9-plugin-partial-fallback.log`
