# OpenCode Profiles Runbook

This directory stores deterministic OpenCode profile files for local integration checks.

## Baseline profile

- File: `.integration/profiles/opencode.baseline.jsonc`
- Purpose: minimal ACP baseline with pinned provider/model defaults
- Plugin policy: baseline is plugin-free (no `oh-my-opencode` enablement)

## Activate baseline profile

Run from repository root:

To activate the baseline profile deterministically, run:

```bash
mkdir -p .integration/profiles/.backup
if [ -f opencode.json ]; then cp opencode.json .integration/profiles/.backup/opencode.json.before-baseline; fi
cp .integration/profiles/opencode.baseline.jsonc opencode.json
```

Optional preflight:

```bash
opencode models
```

## Rollback and restore

If a previous root config backup exists, restore it:

```bash
cp .integration/profiles/.backup/opencode.json.before-baseline opencode.json
```

If no previous config existed, rollback by removing the temporary baseline file:

```bash
rm -f opencode.json
```

Post-restore sanity check:

```bash
opencode models
```
