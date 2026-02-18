# Plugin Capability Validation Suite (Core ACP Path)

## Scope

- Execution root: `happy-opencode-local-integration`.
- Goal: validate plugin-related **core** capabilities that are required for ACP-path rollout checks.
- Evidence targets:
  - `.sisyphus/evidence/task-9-plugin-core-check.log`
  - `.sisyphus/evidence/task-9-plugin-partial-fallback.log`
- Core gate is intentionally tmux-independent; tmux checks stay in `.integration/harness/tmux-optional.md`.

## Core Pass Gate (Required)

All core checks below must be executed and logged.

### C1: Agent availability in ACP path

Command:

```bash
opencode agent --help
```

Pass criteria:

- command exits `0`
- output includes `manage agents`
- output includes `opencode agent list`

Fail criteria:

- non-zero exit or missing expected markers

### C2: Hook toggle visibility in rollout profile

Command:

```bash
grep -n "disabled_hooks\|tmux\|plugin_load_timeout_ms" .integration/profiles/opencode.omo-core.jsonc
```

Pass criteria:

- `disabled_hooks` is present
- `tmux` gate is present and remains optional
- `plugin_load_timeout_ms` is present

Fail criteria:

- any required gate key missing

### C3: MCP visibility command behavior

Command:

```bash
opencode mcp ls
```

Pass criteria:

- command exits `0`
- output includes `MCP Servers` header
- either active server entries exist **or** explicit `No MCP servers configured` appears

Fail criteria:

- command fails unexpectedly
- output is malformed or empty

### C4: LSP/AST capability availability (where applicable)

Primary probe:

```bash
opencode mcp ls
```

Interpretation:

- If LSP/AST-related MCP entries are visible, mark `STATUS=PASS`.
- If no MCP servers are configured, mark `STATUS=PARTIAL_ACCEPTED` and execute fallback path `F2`.

Important:

- LSP/AST availability is **observed capability**, not a hard blocker for core ACP gate in this environment.

## Accepted Partial Behaviors and Fallback Paths

### P1: `happy` binary unavailable

Trigger:

```bash
happy --help
```

Accepted status:

- `STATUS=BLOCKED_MISSING_BINARY`

Fallback `F1`:

1. Run ACP checks directly with `opencode acp --cwd "$PWD"`.
2. Preserve exact stderr in evidence.
3. Add remediation: install/restore `happy` in `PATH` before re-running full happy-path checks.

### P2: Unsupported ACP method returns structured error

Trigger:

```bash
echo '{"jsonrpc":"2.0","id":99,"method":"invalid.method","params":{}}' | opencode acp --cwd "$PWD"
```

Accepted status:

- `STATUS=PASS` when structured `-32601` (`Method not found`) is returned

Fallback `F2`:

1. Continue only with documented/supported ACP methods.
2. Do not treat unsupported methods as required capabilities.

### P3: MCP/LSP/AST not visible in current runtime

Trigger:

```bash
opencode mcp ls
```

Accepted status:

- `STATUS=PARTIAL_ACCEPTED` when output is `No MCP servers configured`

Fallback `F3`:

1. Keep core gate focused on command availability + profile gate integrity.
2. Keep `lsp: false` baseline and skip AST-dependent assertions.
3. Re-run extended checks only after MCP servers are explicitly configured.

## Explicit Exclusions from Core Gate

- tmux prerequisite enforcement (`inside tmux`, `--port` coupling) is advanced/optional.
- tmux server orchestration and session multiplexing are non-blocking for Task 9 core pass.
- Any advanced post-MVP plugin checks must not fail this core gate.

## Evidence Contract (Task 9)

### Core check log

- File: `.sisyphus/evidence/task-9-plugin-core-check.log`
- Must include command outputs for C1, C2, C3, C4.
- Must include per-check status (`PASS` or accepted partial marker).

### Partial/fallback log

- File: `.sisyphus/evidence/task-9-plugin-partial-fallback.log`
- Must include at least one partial/unsupported trigger and the executed fallback.
- Must preserve exact stderr for blocked runtime paths.

## Quick Verification Commands

```bash
grep -n "Core Pass Gate\|Accepted Partial Behaviors\|Fallback\|Explicit Exclusions" .integration/harness/plugin-capabilities.md
grep -n "C1\|C2\|C3\|C4\|P1\|P2\|P3" .integration/harness/plugin-capabilities.md
```
