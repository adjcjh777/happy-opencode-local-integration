# Version Pin Matrix

This document defines deterministic version pins for `happy-coder`, `opencode-ai`, and `oh-my-opencode` local integration.

## Component version matrix

| Component | Pin type | Pinned version | Scope | Notes |
| --- | --- | --- | --- | --- |
| happy-coder | exact | 0.13.2 | CLI runtime | Primary orchestrator binary; runtime probe currently blocked (missing `happy`, see DRIFT-001) |
| opencode-ai | exact | 1.2.5 | MCP/agent runtime | Must match protocol behavior in this matrix |
| oh-my-opencode | exact | 0.9.3 | workflow layer | Provides orchestrated task pipeline |
| Node.js | exact | 22.22.0 | local runtime | Required by wrapper scripts |
| npm | exact | 10.9.4 | package manager | Used only for deterministic install |

## Pinning policy

- no-floating-latest rule: never use `latest`, `*`, `^`, `~`, floating tags, or floating branches in integration manifests.
- Every release candidate must reference exact versions from this matrix before merge.
- Any version change requires a matrix PR, explicit reviewer sign-off, and evidence refresh.

## upgrade window and rollback policy

- upgrade window: one scheduled monthly window, second Tuesday, 09:00-12:00 UTC.
- Out-of-window upgrades are blocked unless severity is security-critical.
- rollback target: keep one known-good previous matrix snapshot for immediate restoration.
- rollback SLA: restore previous pinned set within <= 15 minutes after failed smoke checks.

## Rollout safety gates

1. Validate pins in a local dry run with exact versions only.
2. Run integration smoke tests on Linux first, then macOS, then WSL.
3. Promote only if all environments pass and no protocol drift is observed.
4. If any gate fails, execute rollback to previous known-good matrix.

## Drift tracking (pins vs observed runtime)

Version pins in this matrix are normative. Any mismatch observed at runtime must be recorded as explicit drift evidence; do not silently assume parity.

| Drift ID | Observed signal | Status meaning | Required handling |
| --- | --- | --- | --- |
| DRIFT-001 | `happy` binary missing in rollout probes | blocked | Keep rollout blocked until `happy` is installed and probes are re-run. |
| DRIFT-002 | `opencode mcp ls` shows `No MCP servers configured` | deferred/partial | Keep MCP/LSP/AST coverage marked partial; do not claim full readiness. |
| DRIFT-003 | root `opencode.json` missing before rollback snapshot/probe | blocked | Record missing root config explicitly and retry only after baseline restore. |
| DRIFT-004 | observed runtime version differs from a pinned matrix version | drift | Open a matrix drift record and either rollback runtime or update the matrix via reviewed PR. |
