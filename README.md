# Happy x OpenCode x Oh-My-OpenCode Local Integration

This repository is an isolated execution workspace for integrating `slopus/happy`, `anomalyco/opencode`, and `code-yeongyu/oh-my-opencode`.

The work follows the PRD-derived execution plan in `.sisyphus/plans/happy-opencode-ohmy-integration-plan.md` and keeps upstream repositories unchanged.

## Project Goals

- Build a staged, reversible integration path (`baseline -> plugin core -> optional advanced`).
- Validate ACP and plugin capabilities with command-level harnesses.
- Produce evidence-backed runbooks and go/no-go decision artifacts.
- Preserve blocker truth instead of overstating readiness.

## Scope Boundaries

- Included: local profiles, harnesses, runbooks, reports, evidence.
- Excluded: modifying upstream `opencode` and `oh-my-opencode` source trees.

## Repository Layout

- `.integration/`
  - `profiles/`: baseline and plugin-gated config profiles
  - `harness/`: ACP/plugin/tmux/config-drift verification procedures
  - `runbooks/`: preflight, incident triage, rollback automation
  - `reports/`: dry-run, acceptance, go/no-go decision package
- `.sisyphus/evidence/`
  - task-level evidence logs
  - `final-qa/` replay bundle (`status.json`, per-scenario logs, summary)

## Current Status (Latest Evidence)

Source: `.sisyphus/evidence/final-qa/status.json`

- Verdict: `NO_GO_BLOCKED`
- Scenarios: `5/8` pass
- Integration checks: `4/7` pass
- Edge cases tested: `3/3`

### Active Blockers

- `happy` binary missing in runtime (`BLOCKED_MISSING_BINARY`)
- MCP registry not configured (`No MCP servers configured` -> deferred visibility)
- root `opencode.json` probe missing in rollback checkpoint path

See:

- `.integration/reports/go-no-go.md`
- `.integration/reports/acceptance-report.md`
- `.integration/reports/dry-run-results.md`

## Quick Start (Reproduce Baseline Checks)

Run from repository root:

```bash
which opencode && opencode --version
opencode models
opencode mcp ls
happy acp opencode --verbose
```

If `happy` is not installed, install and retry:

```bash
npm install -g happy-coder
```

## Recommended Next Execution Wave

1. Restore runtime prerequisites (`happy` in `PATH`, root `opencode.json`, `.opencode/oh-my-opencode.jsonc`).
2. Configure at least one MCP server baseline and re-run plugin visibility checks.
3. Re-run baseline/plugin/rollback verification and refresh `final-qa/status.json`.
4. Re-evaluate go/no-go based on updated evidence.

## Key Plan and Evidence Entrypoints

- Plan: `.sisyphus/plans/happy-opencode-ohmy-integration-plan.md`
- Boulder state: `.sisyphus/boulder.json`
- Final QA status: `.sisyphus/evidence/final-qa/status.json`
- Go/No-Go package: `.integration/reports/go-no-go.md`
