# Evidence Checklist by Gate

Use this checklist to enforce gate-aligned, deterministic evidence collection.

## Global rules

- Naming must follow `task-{N}-{scenario-slug}.ext` for non-`final-qa` task artifacts.
- Every gate-level release decision must include both happy path and failure path evidence.
- `final-qa` replay artifacts must be stored under `.sisyphus/evidence/final-qa/` as numbered `NN-*.log` files plus `status.json` and `summary.md`.
- New gate-level artifacts must contain `Task`, `Gate`, `Scenario`, `Status`, and `Evidence-Id` fields.
- Current/legacy task artifacts are valid when deterministic naming passes and task/scenario/status markers are present; `Evidence-Id` may be derived from filename when absent.
- Preserve blocker truth (`missing happy`, `No MCP servers configured`, missing root `opencode.json`) as explicit `blocked`/`deferred` evidence states.

## Phase 0

- [ ] happy path command evidence recorded
- [ ] happy path observability evidence recorded
- [ ] happy path decision evidence recorded
- [ ] failure path command evidence recorded
- [ ] failure path observability evidence recorded
- [ ] failure path decision evidence recorded
- [ ] gate artifacts mapped to deterministic filenames

## Phase 1

- [ ] happy path command evidence recorded
- [ ] happy path observability evidence recorded
- [ ] happy path decision evidence recorded
- [ ] failure path command evidence recorded
- [ ] failure path observability evidence recorded
- [ ] failure path decision evidence recorded
- [ ] gate artifacts mapped to deterministic filenames

## Phase 2

- [ ] happy path command evidence recorded
- [ ] happy path observability evidence recorded
- [ ] happy path decision evidence recorded
- [ ] failure path command evidence recorded
- [ ] failure path observability evidence recorded
- [ ] failure path decision evidence recorded
- [ ] gate artifacts mapped to deterministic filenames

## Go/No-Go

- [ ] happy path release-readiness evidence recorded
- [ ] happy path observability evidence recorded
- [ ] failure path rollback-readiness evidence recorded
- [ ] failure path observability evidence recorded
- [ ] final decision evidence recorded as `pass` or `fail`
- [ ] all artifacts satisfy deterministic filename contract

## Legacy/current compatibility checks

- [ ] filename matches deterministic `task-{N}-{scenario-slug}.ext` contract
- [ ] artifact contains either `Task:` or `TASK=` marker
- [ ] artifact contains either `Scenario:` or `SCENARIO=` marker
- [ ] artifact contains either `Status:` or `STATUS=` marker
- [ ] `Evidence-Id` present, or derivable from deterministic filename for legacy artifacts

## Final-QA replay bundle checks

- [ ] `.sisyphus/evidence/final-qa/` contains required numbered `NN-*.log` replay logs
- [ ] `.sisyphus/evidence/final-qa/status.json` exists
- [ ] `.sisyphus/evidence/final-qa/summary.md` exists
