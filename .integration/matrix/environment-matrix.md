# Environment Support Matrix

This matrix fixes the supported execution environments for deterministic and rollout-safe local integration.

## Support tiers

| Environment | Tier | Status | Constraints |
| --- | --- | --- | --- |
| Linux (Ubuntu 22.04/24.04) | Tier 1 | Supported | Baseline reference environment |
| macOS (Sonoma 14.x, Sequoia 15.x) | Tier 1 | Supported | Use system `bash` or GNU `bash` 5.x |
| WSL2 (Windows 11 + Ubuntu 22.04/24.04) | Tier 2 | Supported with caveats | Ensure filesystem path consistency and loopback networking |

## Integration prerequisites

| Item | Required | Pinned/Policy |
| --- | --- | --- |
| ACP transport | Yes | Local-only `ACP` endpoint, no remote relay |
| CLI bind port | Yes | Fixed `--port 13127`, no dynamic port selection in shared scripts |
| tmux | Optional advanced prerequisite | Required only for multi-agent parallel orchestration |
| Shell | Yes | `bash` 5.x recommended for script parity |

## Rollout-safe environment policy

- All verification starts on Linux Tier 1, then mirrors to macOS Tier 1, then WSL Tier 2.
- Keep `ACP` local, avoid cross-host transport during rollout to reduce variability.
- Keep `--port` pinned in all command examples and helper scripts to avoid accidental conflicts.
- Enable `tmux` only in advanced sessions where parallel worker isolation is needed.
