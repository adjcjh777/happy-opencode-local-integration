# Tmux Optional Capability Check and Fallback Workflow

## Scope

- Execution root: `happy-opencode-local-integration`.
- This harness is **optional** and remains **non-blocking** for MVP pass eligibility.
- Goal: validate tmux capability when available, then route to a deterministic **fallback** path when not available.
- Evidence target: `.sisyphus/evidence/task-11-tmux-pass.log` and `.sisyphus/evidence/task-11-tmux-fallback.log`.

## Prerequisite Checks (Tmux Path)

### 1) Check whether session is inside tmux

Command:
```bash
if [ -n "$TMUX" ]; then
  echo "inside tmux"
else
  echo "not inside tmux"
fi
```

Interpretation:
- `inside tmux`: continue tmux capability checks.
- `not inside tmux`: treat as `prerequisite_not_met`, then execute fallback workflow.

### 2) Check server mode and `--port` context

Command:
```bash
opencode --help | grep -- "--port"
happy acp opencode --help | grep -E "server|port"
```

Interpretation:
- `--port` present and server/port context visible: prerequisite satisfied for tmux-capable path.
- missing `--port` or missing server context: mark `prerequisite_not_met`, then route fallback.

### 3) Check port allocation intent before tmux path

Command:
```bash
PORT="${PORT:-13127}"
echo "target --port ${PORT}"
```

Interpretation:
- Port selection recorded and aligned with pinned `--port 13127`: prerequisite evidence complete.
- Port selection unavailable, or mismatched from pinned `13127` without an explicit waiver: treat as `prerequisite_not_met`, then route fallback.

## Decision Rules

`tmux-capable` when all prerequisites pass:
- running inside tmux
- server mode/`--port` context confirmed
- target port recorded

`tmux-not-capable` when any prerequisite fails:
- this is an **optional** capability miss
- this is explicitly **non-blocking** for MVP
- fallback workflow must run instead of failing the baseline gate

## Non-Tmux Fallback Workflow (MVP-safe)

When tmux prerequisites are not met, run this fallback workflow:

1. Keep `tmux.enabled=false` (do not move tmux checks into mandatory baseline gate).
2. Execute plugin-free baseline path from `.integration/runbooks/baseline-preflight.md`.
3. Record fallback evidence with `Task`, `Scenario`, `Status`, timestamp, and failed prerequisite key.
4. Continue MVP verification as pass-eligible when baseline checks succeed.

This fallback path preserves MVP eligibility and keeps tmux validation in post-MVP advanced scope.

## Minimum Evidence Contract for Task 11

- `task-11-tmux-pass.log`: captures successful prerequisite evaluation (inside tmux + `--port` context).
- `task-11-tmux-fallback.log`: captures prerequisite miss and executed fallback path.
- Both logs must include `Task`, `Scenario`, `Status`, and timestamp.
