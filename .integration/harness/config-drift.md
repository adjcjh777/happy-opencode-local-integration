# Config Drift and Diff Detection Workflow

## Scope

- Execution root: `happy-opencode-local-integration`.
- Goal: detect both controlled drift and env-induced drift using effective behavior, not only file diffs.
- Evidence target: `.sisyphus/evidence/task-10-drift-positive.log` and `.sisyphus/evidence/task-10-env-override.log`.

## Baseline Inputs

- Root profile: `opencode.json` (managed from `.integration/profiles/opencode.baseline.jsonc` or rollout profile).
- Plugin gate profile: `.opencode/oh-my-opencode.jsonc` (when plugin rollout wave is active).
- Precedence env keys: `OPENCODE_CONFIG`, `OPENCODE_CONFIG_DIR`, `OPENCODE_CONFIG_CONTENT`, `OPENCODE_DISABLE_DEFAULT_PLUGINS`.
- Provider env keys (presence check only): `OPENAI_API_KEY`, `ANTHROPIC_API_KEY`, `OPENROUTER_API_KEY`, `GEMINI_API_KEY`, `XAI_API_KEY`.

## Snapshot Points by Rollout Wave

For each rollout wave, take a snapshot before and after execution.

| Rollout wave | snapshot point | Required capture |
| --- | --- | --- |
| Wave 0 (Phase 0 baseline) | `snapshot:wave0:pre`, `snapshot:wave0:post` | Config checksums, precedence env fingerprint, `opencode models` result, `happy acp opencode --verbose` startup outcome |
| Wave 1 (Phase 1 gated plugin core) | `snapshot:wave1:pre`, `snapshot:wave1:post` | Same as Wave 0 plus gate values (`disabled_hooks`, `tmux.enabled`, `experimental.plugin_load_timeout_ms`) |
| Wave 2 (Phase 2 optional advanced) | `snapshot:wave2:pre`, `snapshot:wave2:post` | Same as Wave 1 plus optional gate deltas and rollback marker |
| Wave 3 (Go/No-Go) | `snapshot:go-no-go:pre`, `snapshot:go-no-go:post` | Final effective behavior signature and decision-ready drift summary |

## Effective-Configuration Comparison Steps

1. Collect source-layer snapshot:
   - hash `opencode.json` and `.opencode/oh-my-opencode.jsonc` (if present)
   - record precedence env key presence/absence (never print secret values)
2. Collect effective behavior snapshot:
   - run `opencode models` and capture exit code + provider routing signals
   - run `opencode mcp ls` and capture enabled component list shape
   - run `happy acp opencode --verbose` and capture startup/handshake status
3. Normalize comparison fields:
   - include only deterministic fields (exit code, key names, enabled/disabled state)
   - exclude timestamps and transient request ids
4. Compare `pre` vs `post` snapshot for each wave:
   - if files changed but effective behavior unchanged, classify as low-risk doc/config drift
   - if effective behavior changed without intended gate delta, classify as actionable drift
5. Record drift classification and remediation action in evidence logs.

## Controlled Drift Test Path (Positive Detection)

Use a deterministic, reversible drift to prove the harness can detect drift.

1. Start from known-good baseline for current wave.
2. Introduce one controlled drift only, for example:
   - set `tmux.enabled` from `false` to `true`, or
   - change `experimental.plugin_load_timeout_ms` from `10000` to `12000`.
3. Re-run effective behavior probes.
4. Expect drift classification to move from `none` to `gate_drift`.
5. Apply remediation and verify classification returns to `none`.

## Env Override Detection Path

This path catches hidden overrides that bypass file-only review.

1. Before every snapshot, check precedence env keys.
2. If `OPENCODE_CONFIG_CONTENT` is set, mark `env override` immediately (highest priority drift signal).
3. If `OPENCODE_CONFIG`, `OPENCODE_CONFIG_DIR`, or `OPENCODE_DISABLE_DEFAULT_PLUGINS` is set unexpectedly, mark `env override`.
4. Check provider env key presence drift:
   - unexpected provider key removal can break `opencode models`/runtime auth
   - unexpected provider key addition can route behavior through unintended provider path
5. Re-run effective behavior probes to confirm env-induced drift impact.

## Drift Classes and Remediation

| drift class | Detection signal | Risk | remediation |
| --- | --- | --- | --- |
| `gate_drift` | Gate fields differ from rollout target (`disabled_hooks`, `tmux.enabled`, timeout) | Medium | Restore profile from `.integration/profiles/opencode.omo-core.jsonc`, rerun probes |
| `env_override_drift` | `OPENCODE_CONFIG_CONTENT` or other precedence env key set unexpectedly | High | `unset` override env vars, restart shell/session, rerun snapshots |
| `provider_env_drift` | Provider env presence differs from expected baseline | High | Restore approved provider env set via secret manager, rerun `opencode models` |
| `effective_behavior_drift` | Probe outputs differ without approved config change | High | Block rollout, execute rollback runbook, capture root-cause note |
| `managed_layer_drift` | Runtime indicates managed config behavior not reflected in local files | High | Escalate to managed-layer owner, align policy with runtime precedence, re-baseline snapshots |

## Remediation Verification

After remediation, all conditions must pass:

- `snapshot` comparison returns no unexplained `drift`.
- No active `env override` remains in precedence env keys.
- `opencode models`, `opencode mcp ls`, and `happy acp opencode --verbose` return expected effective behavior for the wave.
- Evidence files include `drift` class and `remediation` outcome.

## Minimum Evidence Contract for Task 10

- `task-10-drift-positive.log`: controlled drift introduced, detected, remediated.
- `task-10-env-override.log`: env override detected (`OPENCODE_CONFIG_CONTENT` path), remediated, and behavior restored.
- Each evidence file must include `Task`, `Scenario`, `Status`, and timestamp.
