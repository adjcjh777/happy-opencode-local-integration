# Incident Triage Flow (Deterministic)

## Scope

- Execution root: `happy-opencode-local-integration`.
- Goal: map symptom -> root-cause axis -> deterministic action with no manual guessing.
- Coverage classes: `auth`, `config`, `plugin_load`, `acp_parity`, `environment`.
- Terminal safety rule: if branch verification fails once, execute rollback terminal branch.

## Inputs and Logging Contract

Create one incident record before triage:

```bash
INCIDENT_ID="inc-$(date +%Y%m%d-%H%M%S)"
LOG_FILE=".sisyphus/evidence/${INCIDENT_ID}.triage.log"
printf "INCIDENT_ID=%s\nSTART_TS=%s\n" "$INCIDENT_ID" "$(date -Iseconds)" >> "$LOG_FILE"
```

Record every branch decision as:

```text
STEP=<id> CLASS=<auth|config|plugin_load|acp_parity|environment> RESULT=<pass|fail|rollback>
```

## Ordered Triage Router

Run checks in this strict order. First positive match wins.

| Step | Symptom signal | Root-cause axis | Deterministic check | Branch |
| --- | --- | --- | --- | --- |
| R1 | auth error (`401`, `403`, `auth required`) | `auth` | `happy auth status` non-zero OR `opencode models` returns auth/provider error | `B-AUTH` |
| R2 | unexpected runtime behavior without file delta | `config` | precedence env keys set (`OPENCODE_CONFIG*`, `OPENCODE_DISABLE_DEFAULT_PLUGINS`) OR drift markers in config checks | `B-CONFIG` |
| R3 | plugin startup timeout or partial init | `plugin_load` | stderr contains `timeout`/`partial` OR gate values not matching profile (`disabled_hooks`, `tmux.enabled`, timeout) | `B-PLUGIN` |
| R4 | ACP command mismatch or unsupported behavior confusion | `acp_parity` | `opencode acp --cwd "$PWD"` fails OR protocol probe returns unexpected non-structured error | `B-ACP` |
| R5 | missing binaries/runtime prerequisites | `environment` | `which happy` or `which opencode` fails; PATH shadow/wrong binary; unsupported runtime prerequisites | `B-ENV` |
| R6 | no class conclusively verified in one pass | `unknown` | no branch reaches pass criteria after one deterministic attempt | `T-ROLLBACK-VERIFY` |

## Branch Actions

### B-AUTH (Identity/Auth Axis)

Checks:

```bash
happy auth status
opencode models
```

Decision criteria:

- If both commands exit `0`: `RESULT=pass`, continue service validation.
- If either command returns auth/provider failure: perform action set below.

Action set:

1. Re-authenticate (`happy auth`) and restore approved provider credentials via secret manager.
2. Re-run the two checks exactly once.
3. If still failing, set `RESULT=rollback` and jump to `T-ROLLBACK-VERIFY`.

### B-CONFIG (Config/Precedence Axis)

Checks:

```bash
for key in OPENCODE_CONFIG OPENCODE_CONFIG_DIR OPENCODE_CONFIG_CONTENT OPENCODE_DISABLE_DEFAULT_PLUGINS; do
  if [ -n "${!key+x}" ]; then
    printf "presence:%s=present\n" "$key"
  else
    printf "presence:%s=absent\n" "$key"
  fi
done
grep -n "drift\|env override\|remediation" .integration/harness/config-drift.md
```

Decision criteria:

- If unexpected precedence env keys are present: classify `env_override_drift`.
- If drift class indicates unexplained effective behavior change: classify actionable config drift.

Action set:

1. `unset OPENCODE_CONFIG OPENCODE_CONFIG_DIR OPENCODE_CONFIG_CONTENT OPENCODE_DISABLE_DEFAULT_PLUGINS`.
2. Restore profile targets from `.integration/profiles/opencode.baseline.jsonc` and `.integration/profiles/opencode.omo-core.jsonc` policy values.
3. Re-run drift checks once.
4. If drift remains, set `RESULT=rollback` and jump to `T-ROLLBACK-VERIFY`.

### B-PLUGIN (Plugin Load Axis)

Checks:

```bash
grep -n "disabled_hooks\|tmux\|plugin_load_timeout_ms" .integration/profiles/opencode.omo-core.jsonc
opencode mcp ls
```

Decision criteria:

- `plugin_load_timeout_ms` missing or changed from rollout target, or timeout/partial-init signal appears: plugin-load fault confirmed.
- `opencode mcp ls` can be `No MCP servers configured` (accepted partial), but must not be malformed/fatal.

Action set:

1. Re-apply conservative gate defaults (`disabled_hooks`, `tmux.enabled=false`, timeout baseline).
2. If partial init residue is suspected, run cleanup sequence in `.integration/runbooks/rollback.md` section `Partial-Plugin-Init Residue Cleanup`.
3. Re-run checks once.
4. If timeout/partial state persists, set `RESULT=rollback` and jump to `T-ROLLBACK-VERIFY`.

### B-ACP (ACP Parity Axis)

Checks:

```bash
opencode acp --cwd "$PWD"
echo '{"jsonrpc":"2.0","id":99,"method":"invalid.method","params":{}}' | opencode acp --cwd "$PWD"
```

Decision criteria:

- Expected unsupported-method response is structured `-32601 Method not found`.
- Non-structured transport crash/hang/non-zero without deterministic error marker is ACP parity failure.

Action set:

1. Restrict to documented ACP method set only.
2. Verify cwd and runtime invocation match baseline harness conventions.
3. Re-run parity checks once.
4. If ACP transport remains unhealthy, set `RESULT=rollback` and jump to `T-ROLLBACK-VERIFY`.

### B-ENV (Environment Axis)

Checks:

```bash
which happy && happy --version
which opencode && type -a opencode && opencode --version
```

Decision criteria:

- Missing binary, wrong binary precedence, or broken runtime prerequisites is an environment class failure.

Action set:

1. Repair PATH and binary installation.
2. Re-run checks once.
3. If runtime still fails, set `RESULT=rollback` and jump to `T-ROLLBACK-VERIFY`.

## Terminal Branch: T-ROLLBACK-VERIFY

When any branch ends with `RESULT=rollback`, execute this terminal branch immediately:

1. Execute rollback automation flow in `.integration/runbooks/rollback-automation.md`.
2. Require post-rollback verification commands to pass before closure.
3. Record closure line in incident log:

```text
STEP=T-ROLLBACK-VERIFY RESULT=rollback VERIFIED=<yes|no>
```

Incident closes only when `VERIFIED=yes`.

## Simulated Scenario (Task 12 QA)

Scenario: plugin startup timeout during Wave 1 gated rollout.

Deterministic walk:

1. Symptom: startup logs include `timeout` marker.
2. Router: `R3` match -> `B-PLUGIN`.
3. `B-PLUGIN` re-applies gate defaults and residue cleanup once.
4. If timeout persists, branch terminal state is `RESULT=rollback`.
5. Mandatory terminal action: `T-ROLLBACK-VERIFY` (rollback plus verification commands).

This guarantees triage ends with explicit rollback + verification, not ambiguous operator judgment.
