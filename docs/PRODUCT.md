# happy-opencode Product Brief

## Positioning

happy-opencode is a local-first integration workspace that combines:

- `happy` for remote-control and ACP entrypoint ergonomics
- `opencode` for core coding-agent runtime
- `oh-my-opencode` for orchestration overlays and optional advanced workflows

The product focus is practical operator execution: predictable bootstrap, explicit verification, and rollback-safe delivery.

## Value Proposition

### value proposition

- Turn a complex three-project integration into a reproducible local workflow.
- Reduce time-to-first-runnable state with bootstrap and health-check entrypoints.
- Keep release decisions evidence-backed, not assumption-based.

## Target Users

### target users

- Individual builders who want a guarded path from local setup to ACP runtime.
- Small engineering teams evaluating happy/opencode orchestration before wider rollout.
- DevOps-minded maintainers who require rollback and auditability before adoption.

## Key Scenarios

### key scenarios

1. **First-time setup**: install runtime, restore baseline config, verify health checks.
2. **Integration validation**: run ACP smoke + plugin capability + drift/rollback probes.
3. **Incident recovery**: route through deterministic triage and execute rollback automation.
4. **Release gating**: make go/no-go decision from final QA evidence.

## Differentiation

### differentiation

- Evidence-first model: reports and logs are first-class artifacts, not afterthoughts.
- Atomic iteration workflow: one feature slice, review, verify, commit, push.
- Honest readiness posture: blocked/deferred statuses are preserved until runtime proof changes.

## Current Release Posture

- Current evidence baseline historically recorded `NO_GO_BLOCKED`.
- Personal rollout policy: `proceed with guardrails` when blocker truth is explicit and bounded.
- Team rollout policy: `defer` until critical runtime blockers are resolved and re-verified.

Decision anchors:

- `.integration/reports/go-no-go.md`
- `.integration/reports/acceptance-report.md`
- `.sisyphus/evidence/final-qa/status.json`

## Adoption Guardrails

- Do not claim production readiness if final QA still contains critical blockers.
- Do not skip rollback checkpoints when changing runtime or profile behavior.
- Do not hide missing prerequisites (for example, missing MCP baseline).

## Call to Action

### call to action

1. Run `bash scripts/bootstrap-runtime.sh`.
2. Run `bash scripts/check-runtime.sh`.
3. Configure baseline MCP with `opencode mcp add`.
4. Re-run validation runbooks and refresh final QA status.
5. Re-evaluate rollout recommendation using go/no-go criteria.

If you are piloting this in a team, start with a personal guarded rollout and promote only after evidence confirms blocker closure.
