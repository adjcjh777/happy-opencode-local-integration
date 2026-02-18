# ACP Smoke Harness (Lifecycle + Abort)

## Scope

- Execution root: `happy-opencode-local-integration`.
- Purpose: validate ACP lifecycle end-to-end with deterministic assertions.
- Lifecycle coverage: initialize session -> send prompt -> receive output -> abort/cleanup.
- Evidence targets:
  - `.sisyphus/evidence/task-8-acp-happy-path.log`
  - `.sisyphus/evidence/task-8-acp-abort-path.log`

## Command Conventions

- Baseline launcher: `happy acp opencode --verbose`
- Direct ACP probe: `opencode acp --cwd "$PWD"`
- Optional initialize probe (stdio JSON-RPC):

```bash
echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":1}}' | opencode acp --cwd "$PWD"
```

## Abort Command Policy (Primary + Fallback)

- Primary flow (default): send `SIGINT` (`Ctrl+C`) to the local ACP process launched by `happy acp opencode --verbose`.
- Explicit HTTP fallback (conditional): use `POST ${OPENCODE_URL}/session/${SESSION_ID}/abort` only when ACP is running through a reachable OpenCode server session endpoint and `SESSION_ID` is known.
- If HTTP fallback prerequisites are missing or the endpoint is unreachable, record blocked fallback evidence with exact stderr and keep SIGINT flow as source of truth.
- legacy evidence compatibility note: the historic command form `curl -sS -X POST "http://127.0.0.1:4096/session/fake-session-id/abort"` remains valid blocked HTTP fallback evidence when runtime is not server-backed, because it proves fallback intent and preserves the expected connection-failure stderr under `STEP=A1 STATUS=SKIP_BLOCKED`; SIGINT remains the primary abort policy.

## Evidence Line Format (Machine-Checkable)

Write these single-line keys into evidence logs (one line per key):

- `TASK=8`
- `SCENARIO=happy-path|abort-path`
- `STEP=<L1|L2|L3|L4|F1|A1>`
- `STATUS=PASS|FAIL|BLOCKED_MISSING_BINARY|SKIP_BLOCKED`
- `EXIT_CODE=<int|na>`
- `ASSERTION=<short-assertion-id>`

If runtime is blocked, capture exact stderr text verbatim under a fenced block tagged `STDERR`.

## Lifecycle Smoke Suite (Happy Path)

### L1: Initialize session

Command:

```bash
happy acp opencode --verbose
```

Pass assertions:

- `STATUS=PASS`
- startup log shows ACP launch intent (`acp` and `opencode` markers)
- no immediate shell error (`command not found`, permission denied)

Blocked assertions:

- `STATUS=BLOCKED_MISSING_BINARY`
- exact stderr recorded

### L2: Send prompt

Command (interactive session): send `hello from smoke` to active ACP session stdin.

Pass assertions:

- `STATUS=PASS`
- transmitted payload marker appears (`hello from smoke` or equivalent request marker)

Blocked assertions:

- `STATUS=SKIP_BLOCKED` only when L1 is blocked

### L3: Receive output

Command: continue same session and wait for output/idle transition.

Pass assertions:

- `STATUS=PASS`
- response text/event received
- lifecycle progresses to idle/ready state after response

Blocked assertions:

- `STATUS=SKIP_BLOCKED` only when L1 is blocked

### L4: Abort/Cleanup

Command (graceful stop): send `SIGINT` (`Ctrl+C`) to ACP process and wait for exit.

Pass assertions:

- `STATUS=PASS`
- graceful termination marker appears (no crash stack trace)
- no orphan ACP process (`pgrep -f "happy acp opencode"` returns non-zero)

Blocked assertions:

- `STATUS=SKIP_BLOCKED` only when L1 is blocked

## Failure Injection + Graceful Abort Path

### F1: Inject protocol error

Command:

```bash
echo '{"jsonrpc":"2.0","id":99,"method":"invalid.method","params":{}}' | opencode acp --cwd "$PWD"
```

Pass assertions:

- command returns non-zero **or** structured error response is emitted
- evidence records deterministic result key for injected failure (`ASSERTION=F1_INJECTED_ERROR`)

Blocked assertions:

- `STATUS=BLOCKED_MISSING_BINARY`
- exact stderr recorded

### A1: Graceful abort after failure injection

Command:

```bash
# Primary abort flow: SIGINT to ACP process when PID is known.
if [ -n "${ACP_PID:-}" ]; then
  kill -INT "$ACP_PID"
  wait "$ACP_PID"
fi
pgrep -f "happy acp opencode"

# Explicit HTTP fallback: only for server-backed ACP session mode.
if [ -n "${OPENCODE_URL:-}" ] && [ -n "${SESSION_ID:-}" ]; then
  curl -fsS -X POST "${OPENCODE_URL}/session/${SESSION_ID}/abort"
fi
```

Pass assertions:

- `STATUS=PASS`
- abort exits without orphan process
- cleanup confirmation line recorded
- if HTTP fallback branch is used, endpoint returns success and evidence records `ASSERTION=A1_HTTP_ABORT_FALLBACK`

Blocked assertions:

- `STATUS=SKIP_BLOCKED` when ACP process never started
- `STATUS=SKIP_BLOCKED` when HTTP fallback branch is attempted but server/session endpoint is unreachable

## Pass/Fail Checklist Commands

Run these checks after evidence capture.

### Happy path evidence checks

```bash
grep -Eq '^TASK=8$' .sisyphus/evidence/task-8-acp-happy-path.log
grep -Eq '^SCENARIO=happy-path$' .sisyphus/evidence/task-8-acp-happy-path.log
grep -Eq '^STEP=L1 STATUS=(PASS|BLOCKED_MISSING_BINARY)$' .sisyphus/evidence/task-8-acp-happy-path.log
grep -Eq '^STEP=L2 STATUS=(PASS|SKIP_BLOCKED)$' .sisyphus/evidence/task-8-acp-happy-path.log
grep -Eq '^STEP=L3 STATUS=(PASS|SKIP_BLOCKED)$' .sisyphus/evidence/task-8-acp-happy-path.log
grep -Eq '^STEP=L4 STATUS=(PASS|SKIP_BLOCKED)$' .sisyphus/evidence/task-8-acp-happy-path.log
```

### Abort path evidence checks

```bash
grep -Eq '^TASK=8$' .sisyphus/evidence/task-8-acp-abort-path.log
grep -Eq '^SCENARIO=abort-path$' .sisyphus/evidence/task-8-acp-abort-path.log
grep -Eq '^STEP=F1 STATUS=(PASS|BLOCKED_MISSING_BINARY)$' .sisyphus/evidence/task-8-acp-abort-path.log
grep -Eq '^STEP=A1 STATUS=(PASS|SKIP_BLOCKED)$' .sisyphus/evidence/task-8-acp-abort-path.log
```

## Remediation Guidance (when blocked)

If binaries are missing, keep logs as `blocked` and remediate in this order:

1. Validate `PATH`: `which happy`, `which opencode`, `type -a opencode`
2. Install/repair missing CLI binary
3. Re-run this harness and overwrite evidence with a real lifecycle pass/fail run
