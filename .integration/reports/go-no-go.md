# Go/No-Go Decision Package (Task 15)

## Evidence Basis

- Source report: `.integration/reports/acceptance-report.md` (Task 14)
- Source report: `.integration/reports/dry-run-results.md` (Task 13)
- Source logs: `.sisyphus/evidence/task-13-dry-run-matrix.log`, `.sisyphus/evidence/task-13-failed-gate-rollback.log`

## Criteria

### Classification thresholds

| Classification | Threshold |
| --- | --- |
| proceed now | All critical gates are `pass` or `fixed`; zero unresolved critical blockers; evidence completeness for required gates is 100%. |
| proceed with guardrails | No unresolved critical blocker, but non-critical/optional items can be `deferred` if guardrails, owner, and re-check trigger are explicit. |
| defer | Any unresolved critical blocker remains, or evidence shows a critical gate is `blocked`, or a critical dependency check cannot be executed. |

### Current gate evaluation

| Gate / Area | Current status | Evidence | Classification |
| --- | --- | --- | --- |
| Baseline runtime (happy-mediated ACP path) | blocked (`happy` unavailable) | `.integration/reports/dry-run-results.md#L10`, `.integration/reports/acceptance-report.md#L45` | defer |
| Plugin core visibility (MCP/LSP/AST) | deferred (`No MCP servers configured`) | `.integration/reports/dry-run-results.md#L11`, `.integration/reports/acceptance-report.md#L46` | proceed with guardrails |
| Controlled failed-gate rollback | fixed | `.integration/reports/dry-run-results.md#L13`, `.integration/reports/dry-run-results.md#L26` | proceed now |
| Root plugin-free rollback probe | blocked (`opencode.json` missing in local state) | `.integration/reports/dry-run-results.md#L28`, `.integration/reports/acceptance-report.md#L47` | defer |
| Documentation and traceability package | pass / complete | `.integration/reports/acceptance-report.md#L51`, `.integration/reports/acceptance-report.md#L53` | proceed now |

### Threshold result summary

- Critical blockers present: yes (`happy` missing, root `opencode.json` dependency gap).
- Critical gate status includes `blocked`: yes.
- Therefore, full rollout does not meet `proceed now` or `proceed with guardrails` thresholds.

## Decisions Needed

- DECISION NEEDED: Runtime owner must decide when and how `happy` binary availability is restored in rollout environments, because baseline ACP gate is currently blocked.
- DECISION NEEDED: Platform owner must decide MCP server baseline (minimum required servers and config path), because plugin visibility checks remain deferred with `No MCP servers configured`.
- DECISION NEEDED: Repo/bootstrap owner must decide whether root `opencode.json` is required as a hard precondition for rollback verification, because one rollback probe is blocked by missing root config file.

## Recommendation

### Personal rollout readiness

- Recommendation: proceed with guardrails.
- Scope limit: continue local guarded progress for docs, profile hardening, and rollback rehearsal only.
- Guardrails:
  - Do not claim happy-mediated ACP runtime readiness until `happy` is restored and baseline gate is re-run.
  - Keep MCP/LSP/AST outcomes labeled as deferred until MCP servers are configured and re-validated.
  - Keep root `opencode.json` rollback probe marked blocked until bootstrap decision is applied and re-tested.

### Team rollout readiness

- Recommendation: defer.
- Rationale: team rollout requires evidence completeness at critical gates with zero unresolved critical blockers; current evidence still contains blocked critical items.
- Exit criteria to move from `defer` to `proceed now`:
  1. `happy` binary restored and baseline gate re-run to non-blocked state.
  2. MCP servers configured and plugin visibility checks re-run with explicit pass/deferred policy confirmation.
  3. Root `opencode.json` dependency resolved (or policy-adjusted with approved alternative) and rollback probe re-run successfully.
