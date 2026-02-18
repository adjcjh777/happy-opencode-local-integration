# Feature Gates for `opencode.omo-core.jsonc`

This profile keeps core-safe defaults enabled first, then exposes optional post-MVP advanced switches.

## Gate mapping

| Gate | Default (MVP) | Optional rollout | Rollback |
| --- | --- | --- | --- |
| `disabled_hooks` | `directory-agents-injector`, `agent-usage-reminder` disabled | post-MVP, remove only validated hook blocks | Restore baseline `disabled_hooks` list |
| `tmux.enabled` | `false` | optional post-MVP advanced only after tmux prerequisites pass | Set `tmux.enabled` back to `false` |
| `experimental.plugin_load_timeout_ms` | `10000` | advanced tuning only when plugin startup repeatedly times out | Reset timeout to `10000` |

## Gate details

### Gate: `disabled_hooks`

- Keep non-essential hooks disabled during MVP to reduce surprise automation.
- Optional expansion should remove one hook at a time with ACP smoke checks.
- Rollback: re-apply the baseline disabled list immediately.

### Gate: `tmux.enabled`

- Keep `tmux` integration off by default.
- Enable only in optional post-MVP advanced mode when running inside tmux and using `opencode --port`.
- Rollback: disable `tmux.enabled` and continue with non-tmux flow.

### Gate: `experimental.plugin_load_timeout_ms`

- Keep explicit timeout to avoid hidden startup regressions.
- Use advanced increases in small steps (`+2000ms`) only when required.
- Rollback: return to baseline `10000` and restart the session.

## Rollback checklist

1. Restore baseline gate values in `.opencode/oh-my-opencode.jsonc`.
2. Confirm `disabled_hooks`, `tmux`, and `plugin_load_timeout_ms` match baseline.
3. Re-run local integration smoke checks.
