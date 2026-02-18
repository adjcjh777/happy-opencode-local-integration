# happy-opencode Product Roadmap

This roadmap converts existing PRD and evidence artifacts into a delivery path for a usable local-first `happy + opencode + oh-my-opencode` product.

## Product Target

- Ship a usable MVP for local runtime by tomorrow morning.
- Keep integration isolated in this repository.
- Deliver evidence-backed docs and rollout decisions.

## Current Baseline

- Final QA verdict is `NO_GO_BLOCKED` in `.sisyphus/evidence/final-qa/status.json`.
- Known blockers:
  - missing `happy` binary
  - no MCP servers configured
  - missing root `opencode.json` in rollback probe path

## Roadmap Phases

## Phase 0 - Runtime Unblock (P0, tonight)

Objective: remove hard blockers so baseline runtime is executable.

Deliverables:

- `happy` installed and available in `PATH`
- root `opencode.json` restored from baseline profile
- `.opencode/oh-my-opencode.jsonc` gate defaults restored
- at least one MCP server configured and visible

Exit criteria:

- `which happy && happy --version` exits `0`
- `test -f opencode.json` exits `0`
- `test -f .opencode/oh-my-opencode.jsonc` exits `0`
- `opencode mcp ls` shows at least one configured server or an accepted documented baseline

## Phase 1 - Functional Validation (P0/P1, tonight)

Objective: rerun critical gates and replace blocked evidence with fresh results.

Deliverables:

- rerun baseline preflight checks
- rerun ACP smoke checks (happy path + abort path)
- rerun plugin core checks and rollback checkpoints
- updated final QA summary artifacts

Exit criteria:

- no `BLOCKED_MISSING_BINARY` in refreshed baseline/acp evidence
- rollback checkpoint no longer blocked by missing root config
- updated status reflects actual runtime state

## Phase 2 - Productization and Docs (P1, tonight)

Objective: make workflows executable by another operator with minimal friction.

Deliverables:

- bootstrap/unblock script(s)
- detailed usage manual
- product-facing promotion document

Exit criteria:

- docs contain command-accurate quick start, troubleshooting, and expected outputs
- scripts pass shell syntax checks and are runnable from repo root

## Phase 3 - Release Readiness (P1/P2, tomorrow)

Objective: support guarded personal rollout and prepare team rollout decision.

Deliverables:

- updated `go-no-go` recommendation
- residual risk list with owner/action
- next wave backlog for team rollout

Exit criteria:

- personal rollout path is executable with guardrails
- team rollout decision is evidence-backed (`proceed now` or `defer`)

## Atomic Delivery Rule

For all implementation work in this repo:

1. complete one feature slice
2. run review and verification
3. commit one atomic change
4. push immediately

Each commit must include its own acceptance evidence or verification output references.
