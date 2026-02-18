# Rollback and Recovery Protocol Skeleton

Status: Draft
Owner: Integration Maintainers
Last Updated: 2026-02-18

## Scope

Define an ordered and deterministic fallback flow for failed local integration rollouts.
Flow order is fixed: snapshot -> rollback -> verification.

## Trigger Severity Table

| Severity | Trigger | Signal | Required Action |
| --- | --- | --- | --- |
| SEV-1 | Auth/compliance boundary breach | Control violation in `.integration/policy/auth-and-compliance.md` | Immediate rollback and incident record |
| SEV-2 | Plugin startup timeout or partial plugin initialization | Startup exceeds `plugin_load_timeout_ms` or leaves partial state | Execute rollback plus residue cleanup before retry |
| SEV-3 | Feature gate drift from baseline | `disabled_hooks`, `tmux.enabled`, or timeout value differ from baseline | Run baseline rollback steps and re-check gate values |
| SEV-4 | Version/env mismatch during rollout gate | Pins drift from `.integration/matrix/version-matrix.md` or unsupported environment path | Restore previous known-good pins and re-run environment sequence |

## Baseline Fallback Procedure

### 1) Snapshot

1. Snapshot active root config (`opencode.json`) to the local incident record.
2. Snapshot active plugin gate config (`.opencode/oh-my-opencode.jsonc`) to the same incident record if present.
3. Record active environment tier and rollout step from `.integration/matrix/environment-matrix.md`.

### 2) Rollback Steps

1. Restore root config to baseline profile:
   - Source: `.integration/profiles/opencode.baseline.jsonc`
   - Target: `opencode.json`
2. Restore gate defaults in `.opencode/oh-my-opencode.jsonc` using values from `.integration/profiles/opencode.omo-core.jsonc`:
   - `disabled_hooks`: `directory-agents-injector`, `agent-usage-reminder`
   - `tmux.enabled`: `false`
   - `experimental.plugin_load_timeout_ms`: `10000`
3. Confirm no optional advanced gate remains enabled after rollback.
4. Enforce version rollback target from matrix policy: return to one known-good previous pin set.

### 3) Partial-Plugin-Init Residue Cleanup

Residue cleanup is required when startup fails mid-init, partial plugin writes are detected, or timeout-triggered abort happens.

1. Replace any partial `.opencode/oh-my-opencode.jsonc` content with the baseline gate values above.
2. Ensure `opencode.json` is baseline and plugin-free (no `oh-my-opencode` plugin entry).
3. Reset timeout-related gate value to baseline `10000` before any restart.
4. Do not continue rollout until cleanup and verification both pass.

## Verification

Run verification in this exact order after rollback and cleanup:

1. Gate-value verification: confirm `disabled_hooks`, `tmux.enabled`, and `plugin_load_timeout_ms` match baseline.
2. Config-layer verification: confirm root config and plugin gate config are both baseline state.
3. Version verification: confirm versions match the known-good pin set in `.integration/matrix/version-matrix.md`.
4. Environment verification: execute smoke checks in policy order (Linux -> macOS -> WSL) from `.integration/matrix/environment-matrix.md`.

If any verification step fails, rollback is not complete.

## Rollback SLA Target

- SLA target: restore previous known-good configuration and pinned version set within <= 15 minutes.
- Escalate to incident handling if SLA is at risk or verification remains failing after one retry.

## Blocker Truth That Must Stay Explicit

- `happy` missing in PATH keeps happy-mediated probes in `blocked` state until the runtime prerequisite is fixed.
- `opencode mcp ls` returning `No MCP servers configured` is accepted as partial visibility only, not full MCP readiness.
- missing root `opencode.json` can block pre-rollback snapshot/probe steps; record it explicitly instead of backfilling assumptions.

## Rehearsal Checklist

- [ ] Run this rollback flow in a controlled drill at least once per release cycle.
- [ ] Simulate a plugin startup timeout and verify residue cleanup works deterministically.
- [ ] Simulate feature gate drift and verify rollback restores all baseline values.
- [ ] Capture evidence artifacts for Trigger, Rollback Steps, and Verification sections.
- [ ] Record drill outcome, elapsed time, and any corrective actions in incident notes.
