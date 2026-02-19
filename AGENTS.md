# PROJECT KNOWLEDGE BASE

## OVERVIEW
- Local integration workspace for `happy + opencode + oh-my-opencode`.
- Source of truth is evidence-first: do not claim runtime readiness without matching logs under `.sisyphus/evidence/`.

## STRUCTURE
```text
.
├── .integration/
│   ├── profiles/      # baseline and plugin-gated config templates
│   ├── runbooks/      # preflight, triage, rollback procedures
│   ├── harness/       # ACP/plugin/tmux/drift verification guides
│   └── reports/       # acceptance, dry-run, go-no-go outcomes
├── .sisyphus/evidence/
│   ├── task-*.log|txt # task-level verification artifacts
│   └── final-qa/      # scenario replay bundle + status.json
└── scripts/           # executable bootstrap/check entrypoints
```

## WHERE TO LOOK
| Task | Location | Notes |
|---|---|---|
| Runtime unblock | `scripts/bootstrap-runtime.sh` | Restores local runtime prerequisites |
| Runtime health | `scripts/check-runtime.sh` | Fails fast with explicit missing prerequisites |
| Baseline startup | `.integration/runbooks/baseline-preflight.md` | Baseline checks, no plugin assumptions |
| ACP lifecycle | `.integration/harness/acp-smoke.md` | Happy-path + abort-path probes |
| Plugin visibility | `.integration/harness/plugin-capabilities.md` | C1-C4 checks and partial/deferred policy |
| Incident rollback | `.integration/runbooks/incident-triage.md` + `.integration/runbooks/rollback-automation.md` | Routed recovery with SLA |
| Final readiness | `.integration/reports/go-no-go.md` + `.sisyphus/evidence/final-qa/status.json` | Release decision gate |

## CONVENTIONS
- Keep changes atomic: one feature slice -> review -> verify -> commit -> push.
- Preserve blocker truth (`BLOCKED_*`, `deferred`) until runtime proof changes.
- Use repo-local config (`opencode.json`, `.opencode/oh-my-opencode.jsonc`) as active runtime state.
- Treat `.integration/profiles/*` as templates; runtime files are restored from these templates.

## ANTI-PATTERNS (PROJECT-SPECIFIC)
- Do not rewrite historical evidence logs to make outcomes look better.
- Do not mark `GO` while `final-qa/status.json` still shows unresolved critical blockers.
- Do not skip rollback checkpoints when changing baseline/plugin config.
- Do not edit upstream `opencode` or `oh-my-opencode` source repositories from this workspace.

## COMMANDS
```bash
# Bootstrap runtime prerequisites
bash scripts/bootstrap-runtime.sh

# Check runtime readiness
bash scripts/check-runtime.sh

# Baseline and capability probes
opencode models
opencode mcp ls
happy acp opencode --verbose
```

## NOTES
- Current shell may not support interactive `happy auth` in non-TTY contexts; run auth interactively in a terminal when needed.
- `opencode` config key for lightweight model is `small_model` (not `small`) in current schema.
