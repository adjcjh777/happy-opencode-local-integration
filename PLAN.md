# Overnight Execution Plan (Atomic Iterations)

This plan is for shipping a usable `happy-opencode` MVP overnight with strict atomic commits.

## Ground Rules

- No modifications to upstream `opencode` or `oh-my-opencode` repositories.
- One feature slice per commit.
- Review before every commit.
- Push immediately after each successful commit.

## Sequence

## Slice A - Runtime bootstrap and unblock automation

Goal:

- provide a single local entrypoint to restore baseline runtime prerequisites.

Implementation scope:

- add `scripts/bootstrap-runtime.sh`
- optional helper `scripts/check-runtime.sh`
- no report rewriting in this slice

Review checklist:

- `bash -n scripts/bootstrap-runtime.sh`
- `bash -n scripts/check-runtime.sh` (if added)
- verify commands do not write outside repository

Commit target:

- message pattern: `feat: add runtime bootstrap automation`

## Slice B - Detailed usage documentation

Goal:

- provide an operator-usable manual from fresh machine to validated run.

Implementation scope:

- add `docs/USAGE.md` with:
  - prerequisites
  - install/bootstrap
  - baseline run
  - plugin checks
  - rollback and troubleshooting

Review checklist:

- command blocks are executable and consistent with `.integration/runbooks/*`
- blocker handling is explicit, no false-pass language

Commit target:

- message pattern: `docs: add detailed usage guide for happy-opencode`

## Slice C - Product promotion document

Goal:

- produce external-facing product positioning for adoption.

Implementation scope:

- add `docs/PRODUCT.md` with:
  - value proposition
  - target users
  - key scenarios
  - differentiation
  - rollout call-to-action

Review checklist:

- claims trace back to current capabilities and evidence
- blockers/risk statements remain truthful

Commit target:

- message pattern: `docs: add product positioning and launch brief`

## Slice D - Final consolidation and readiness check

Goal:

- ensure overnight handoff is executable.

Implementation scope:

- update `README.md` links to new scripts/docs
- run final verification commands and capture outputs in summary note

Review checklist:

- `git status` clean after push
- required docs and scripts exist
- ready-to-run command list is present

Commit target:

- message pattern: `chore: finalize overnight delivery checklist`

## Definition of Overnight Done

- runtime bootstrap scripts exist and pass syntax checks
- detailed usage manual exists and is command-accurate
- product promotion document exists and is evidence-aligned
- each slice has its own commit and push
- repository is ready for operator execution tomorrow morning
