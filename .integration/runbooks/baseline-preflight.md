# Baseline Preflight Runbook (Plugin-Free)

## Scope
- This runbook validates the baseline ACP startup path without any plugin-dependent checks.
- Execution root: `happy-opencode-local-integration` repository.
- Fail fast on any non-zero exit unless explicitly documented as expected.

## Preflight Prerequisite Checks

### 1) `happy` binary and version
Command:
```bash
which happy && happy --version
```
Expected:
- `which happy` resolves to a real executable path.
- `happy --version` exits `0` and prints a version.

Failure:
- `which happy` empty or non-zero: `happy` missing from `PATH`.
- non-zero from `happy --version`: broken install or wrong wrapper binary.

### 2) `opencode` binary, PATH sanity, and wrong-binary detection
Command:
```bash
which opencode && type -a opencode && opencode --version
```
Expected:
- `which opencode` points to the intended OpenCode binary.
- `type -a opencode` does not reveal an unexpected shadow binary ahead of expected path.
- `opencode --version` exits `0`.

Failure:
- `which opencode` points to unexpected location (for example old shim/symlink): treat as `PATH` drift / wrong binary.
- `type -a opencode` shows multiple candidates where first entry is not intended binary: fix `PATH` ordering before proceeding.
- non-zero from `opencode --version`: installation damage or incompatible runtime.

### 3) Auth status sanity (baseline)
Command:
```bash
happy auth status
opencode models
```
Expected:
- `happy auth status` exits `0` and indicates authenticated session.
- `opencode models` exits `0` and returns model list (acts as provider/auth preflight).

Failure:
- `happy auth status` returns auth-required error or non-zero: run `happy auth` then repeat check.
- `happy auth status` unknown subcommand: CLI version drift; document version and use current auth command for that version.
- `opencode models` auth/provider error (401/403/missing key): configure credentials and re-run.

## Startup Sequence (`happy acp opencode --verbose`)

Run:
```bash
happy acp opencode --verbose
```

Expected status checkpoints:
1. Command starts without shell-level errors (`command not found`, permission denied).
2. Verbose logs show `happy` launching ACP target `opencode`.
3. ACP handshake progression appears (initialize/request-response activity).
4. Session enters ready/interactive state without immediate crash.
5. Process exit code is `0` when intentionally terminated cleanly.

Failure checkpoints (fail fast):
- Startup exits immediately with non-zero: classify from stderr and stop.
- Handshake never reaches ready state: treat as transport/runtime mismatch.
- Process exits non-zero after partial startup: capture logs and map via table below.

## Fail-Fast Error Mapping (Baseline)

| Signal | Interpretation | Action |
| --- | --- | --- |
| `happy: command not found` | `happy` not installed or `PATH` broken | Install/fix `PATH`, rerun preflight |
| `opencode: command not found` | OpenCode missing from `PATH` | Install/fix `PATH`, rerun preflight |
| `which opencode` points to unexpected path | wrong binary / `PATH` drift | Correct `PATH`, ensure intended binary first |
| `unknown subcommand` on auth check | CLI version drift | Record version, apply matching auth command, retry |
| `401/403` or auth-required from preflight/startup | credentials missing/expired | Re-authenticate, rerun auth and startup checks |
| non-zero exit code from `happy acp opencode --verbose` | baseline startup failed | Capture stderr/verbose logs, resolve root cause before continuing |
| handshake timeout/hang | ACP transport not healthy | Abort process, verify runtime/network/provider prerequisites |

## Exit Code Interpretation Rules
- Exit `0`: checkpoint passed.
- Exit non-zero (`!= 0`): failure by default; do not continue to later stages.
- If outcome is ambiguous, treat as failure and collect logs before retry.

## Execution Note
- Keep this baseline strictly plugin-free: do not add plugin capability checks in this runbook.
