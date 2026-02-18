# Rollback Automation (Baseline Recovery <= 15 minutes)

## Scope

- Execution root: `happy-opencode-local-integration`.
- Objective: deterministic rollback to baseline profile with mandatory verification.
- SLA target: complete rollback and verification within `<= 15 minutes`.

## Trigger to Automation Mode Mapping

| Triage class | Trigger example | Automation mode | Terminal condition |
| --- | --- | --- | --- |
| `auth` | repeated `401`/`403` after one retry | `MODE_AUTH_SAFE` | baseline restored + verification pass |
| `config` | env override or unexplained effective drift | `MODE_CONFIG_RESET` | precedence env cleared + baseline pass |
| `plugin_load` | startup timeout/partial init residue | `MODE_PLUGIN_CLEAN` | residue cleanup + baseline pass |
| `acp_parity` | ACP transport unstable after deterministic retry | `MODE_ACP_RESET` | ACP probe stable + baseline pass |
| `environment` | wrong/missing binary or runtime mismatch unresolved | `MODE_ENV_RECOVER` | baseline files restored; env escalated if binary remains missing |

Mode selection is deterministic: use the class from `.integration/runbooks/incident-triage.md` and run exactly one automation sequence below.

## Prerequisites

```bash
test -f .integration/profiles/opencode.baseline.jsonc
test -f .integration/profiles/opencode.omo-core.jsonc
test -f .integration/runbooks/rollback.md
```

If any prerequisite fails, stop and escalate as `rollback_blocked_precondition`.

## Automation Sequence (Command-Level)

### Phase R0 - Initialize rollback record (target: <= 1 minute)

```bash
START_EPOCH="$(date +%s)"
SLA_SECONDS=900
ROLLBACK_ID="rbk-$(date +%Y%m%d-%H%M%S)"
ROLLBACK_LOG=".sisyphus/evidence/${ROLLBACK_ID}.rollback.log"
printf "ROLLBACK_ID=%s\nSLA_SECONDS=%s\nSTART=%s\n" "$ROLLBACK_ID" "$SLA_SECONDS" "$(date -Iseconds)" >> "$ROLLBACK_LOG"
```

Checkpoint:

- If record creation fails, stop; do not continue with partial rollback evidence.

### Phase R1 - Snapshot current state (target: <= 2 minutes)

```bash
cp opencode.json ".sisyphus/evidence/${ROLLBACK_ID}.opencode.pre.jsonc" 2>/dev/null || true
cp .opencode/oh-my-opencode.jsonc ".sisyphus/evidence/${ROLLBACK_ID}.omo.pre.jsonc" 2>/dev/null || true
for key in OPENCODE_CONFIG OPENCODE_CONFIG_DIR OPENCODE_CONFIG_CONTENT OPENCODE_DISABLE_DEFAULT_PLUGINS; do
  if [ -n "${!key+x}" ]; then
    printf "%s=<present>\n" "$key" >> "$ROLLBACK_LOG"
  fi
done
[ -f opencode.json ] || printf "ROOT_OPENCODE_JSON=missing_pre_snapshot\n" >> "$ROLLBACK_LOG"
```

Checkpoint:

- Snapshot failure is non-blocking only when source file does not exist.
- If `opencode.json` is absent before snapshot, `ROOT_OPENCODE_JSON=missing_pre_snapshot` must be written to rollback log.
- Presence-only env markers are required for `OPENCODE_CONFIG*`; never write raw env values into rollback logs.
- Any other copy error is blocking and must be logged before exit.

### Phase R2 - Restore baseline files and gates (target: <= 5 minutes)

```bash
cp .integration/profiles/opencode.baseline.jsonc opencode.json
mkdir -p .opencode
cat > .opencode/oh-my-opencode.jsonc <<'JSONC'
{
  "disabled_hooks": ["directory-agents-injector", "agent-usage-reminder"],
  "tmux": {
    "enabled": false
  },
  "experimental": {
    "plugin_load_timeout_ms": 10000
  }
}
JSONC
unset OPENCODE_CONFIG OPENCODE_CONFIG_DIR OPENCODE_CONFIG_CONTENT OPENCODE_DISABLE_DEFAULT_PLUGINS
```

Checkpoint:

- `opencode.json` must be baseline profile content.
- Gate file must contain deterministic fallback values shown above.

### Phase R3 - Service reset probes (target: <= 3 minutes)

```bash
which opencode && opencode --version
which happy && happy --version
opencode mcp ls
```

Checkpoint:

- `opencode` probe must exit `0`.
- `happy` probe may be blocked in current environment; if missing, keep status as blocked and continue baseline verification.

### Phase R4 - Mandatory post-rollback verification (target: <= 4 minutes)

All verification commands below are mandatory and ordered.

```bash
grep -n "oh-my-opencode" opencode.json
grep -n "disabled_hooks\|tmux\|plugin_load_timeout_ms" .opencode/oh-my-opencode.jsonc
opencode models
opencode mcp ls
echo '{"jsonrpc":"2.0","id":99,"method":"invalid.method","params":{}}' | opencode acp --cwd "$PWD"
```

verification criteria:

1. `grep -n "oh-my-opencode" opencode.json` returns no match (baseline is plugin-free).
2. gate grep returns all required fallback keys.
3. `opencode models` exits `0`.
4. `opencode mcp ls` exits `0` (including `No MCP servers configured` as accepted partial).
5. ACP invalid method probe returns deterministic structured error (`-32601`) instead of transport crash.

If any verification criterion fails, rollback status is `failed` and incident remains open.

## SLA Checkpoint and Escalation

```bash
END_EPOCH="$(date +%s)"
ELAPSED="$((END_EPOCH - START_EPOCH))"
printf "END=%s\nELAPSED_SECONDS=%s\n" "$(date -Iseconds)" "$ELAPSED" >> "$ROLLBACK_LOG"
if [ "$ELAPSED" -gt "$SLA_SECONDS" ]; then
  printf "SLA_STATUS=breach\n" >> "$ROLLBACK_LOG"
  exit 2
fi
printf "SLA_STATUS=met\n" >> "$ROLLBACK_LOG"
```

SLA policy:

- `SLA met`: rollback + verification completed in `<= 15 minutes`.
- `SLA breach`: elapsed time exceeds `15 minutes`; escalate as SEV-1 operational risk.

## Deterministic Exit States

Write one terminal state line to rollback log:

```text
ROLLBACK_RESULT=success|failed|blocked
VERIFICATION_RESULT=pass|fail
SLA_RESULT=met|breach
```

Only `ROLLBACK_RESULT=success`, `VERIFICATION_RESULT=pass`, and `SLA_RESULT=met` allow incident closure.

## Operator Notes

- This runbook is automation-first and prohibits manual guessing branches.
- Use `.integration/runbooks/incident-triage.md` to classify and route, then execute this rollback automation exactly once per incident attempt.
- Preserve blocker truth in rollback evidence when present: missing `happy`, `No MCP servers configured`, and missing root `opencode.json` pre-snapshot state.
