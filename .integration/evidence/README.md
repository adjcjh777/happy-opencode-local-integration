# Evidence and Observability Schema

This directory defines a deterministic, machine-checkable evidence contract for integration rollout gates.

## Deterministic naming contract

- Task artifact filename format (strict): `task-{N}-{scenario-slug}.ext` for all non-`final-qa` evidence artifacts.
- Canonical regex (strict, required): `^task-[0-9]+-[a-z0-9]+(?:-[a-z0-9]+)*\.(txt|md|log|json)$`
- Gate-profile regex (strict for new gate-level artifacts only): `^task-[0-9]+-(phase-0|phase-1|phase-2|go-no-go)-(happy-path|failure-path)\.(txt|md|log|json)$`
- `final-qa` replay artifact contract (explicit compatibility path): under `.sisyphus/evidence/final-qa/`, accept only numbered `NN-*.log` files plus `status.json` and `summary.md`.

## Valid artifact profiles (current + legacy)

- Profile A (new gate-level): phase/go-no-go artifacts that satisfy the gate-profile regex.
- Profile B (current/legacy task-level): existing artifacts such as `task-8-acp-happy-path.log`, `task-11-tmux-fallback.log`, `task-13-dry-run-matrix.log`.
- Profile C (`final-qa` replay bundle): deterministic replay artifacts in `.sisyphus/evidence/final-qa/` using `NN-*.log`, `status.json`, and `summary.md`.
- Profiles A/B must satisfy the canonical deterministic naming regex.
- `legacy` and current task artifacts are explicitly valid; do not force retroactive renames when deterministic naming already passes.
- Profile C is an explicit directory-scoped exception to `task-{N}-...` filenames and is valid only inside `.sisyphus/evidence/final-qa/`.

Examples:

- `task-5-evidence-schema.txt`
- `task-5-gate-mapping.txt`
- `task-5-phase-0-happy-path.txt`
- `task-5-phase-0-failure-path.txt`
- `task-5-go-no-go-happy-path.json`

## Required artifacts per gate

For gate-level release decisions, every gate MUST include both scenarios:

1. happy-path evidence
2. failure-path evidence

For each scenario, capture at least one artifact from each class below:

- Command evidence: exact command and output
- Observability evidence: log/signals proving expected state transitions
- Decision evidence: gate result (`pass`/`fail`) with rollback or proceed note

## Minimum record format

### Strict record fields (new gate-level artifacts)

Each new gate-level artifact should include machine-parseable lines:

- `Task: <number>`
- `Gate: Phase 0|Phase 1|Phase 2|Go/No-Go`
- `Scenario: happy-path|failure-path`
- `Status: pass|fail|blocked|deferred`
- `Evidence-Id: task-{N}-{scenario-slug}`

### Compatibility fields (current/legacy task artifacts)

Current/legacy task artifacts remain valid when all conditions below are met:

- filename satisfies canonical deterministic regex
- contains `Task`/`TASK`, `Scenario`/`SCENARIO`, and `Status`/`STATUS` markers
- `Evidence-Id` is recommended; when missing, derive it from deterministic filename `task-{N}-{scenario-slug}`
- do not require impossible retroactive fields that were never emitted by older harness runs

## Blocker truth preservation

Evidence must preserve blocked/deferred runtime facts exactly as observed:

- missing `happy` binary
- `No MCP servers configured`
- missing root `opencode.json` in rollback probe context

The same contract applies to local validation and CI replay.
