# Auth and Compliance Source of Truth

Status: Active
Owner: Integration Maintainers
Last Updated: 2026-02-18

## Purpose

Define a single enforceable policy for authentication boundaries and compliance controls in local Happy + OpenCode integration.

## Scope

- Applies to all code and runtime behavior under `happy-opencode-local-integration`.
- Covers machine identity, session transport, model/provider execution, OAuth handling, and ToS-sensitive flows.

## Source-of-Truth Boundary

1. **Happy auth** is the only authority for machine identity and session transport between local agents/services.
2. **OpenCode auth** is the only authority for model runtime identity when invoking model backends.
3. **provider auth** is the only authority for external provider account access (API key, OAuth token, service account).
4. Cross-domain token substitution is forbidden: a token issued for one auth domain cannot be reused in another.

## Control Matrix (Enforceable)

| Control Area | System of Record | Required Behavior | Forbidden Behavior |
| --- | --- | --- | --- |
| Session transport identity | Happy auth | Validate local machine/session identity before transport | Using provider credentials to open local sessions |
| Model/provider execution | OpenCode auth | Resolve provider routing and execute with OpenCode-managed runtime auth | Executing provider calls via Happy auth-only context |
| Provider account access | provider auth | Use provider-issued key/token via approved env/secret channel | Copying provider token into Happy session payload |
| Token lifecycle | provider auth + OpenCode auth | Rotate/revoke according to provider requirements and log control events | Persisting OAuth refresh token in plaintext logs |

## Compliance Guardrails (OAuth and ToS-Sensitive Paths)

### Mandatory

- OAuth consent must be completed through provider-approved flows only.
- ToS-sensitive operations must follow documented provider policy and official SDK/API contracts.
- Token scopes must be least-privilege and mapped to explicit operation classes.
- Every OAuth token use must be traceable to actor, purpose, and timestamp in audit logs.

### Disallowed and Forbidden Flows

- disallowed: credential scraping, cookie replay, or intercepting browser OAuth artifacts for offline reuse.
- disallowed: sharing one user OAuth token across multiple unrelated operators or machines.
- forbidden: generating unofficial bypass adapters that emulate provider login to avoid OAuth consent.
- forbidden: storing provider secrets in source-controlled files, plaintext notepads, or command history.
- forbidden: sending provider token material through Happy auth session metadata.
- forbidden: any flow that conflicts with provider ToS, acceptable-use, or anti-automation clauses.

## Audit Requirements

- Each provider-bound request must record auth domain (`Happy auth`, `OpenCode auth`, `provider auth`) and request purpose.
- Security events to capture: token creation, rotation, revocation, failed auth, denied scope, and policy violation.
- Violations must trigger an explicit deny decision and immutable incident record.

## Operational Checks

Run these checks during policy review or release gating:

```bash
grep -n "Happy auth\|OpenCode auth\|provider auth" .integration/policy/auth-and-compliance.md
grep -n "disallowed\|forbidden\|ToS" .integration/policy/auth-and-compliance.md
grep -n "DECISION NEEDED" .integration/policy/auth-and-compliance.md
```

## Exception Handling

- Temporary exceptions require maintainer approval, ticket reference, explicit expiry date, and rollback plan.
- Expired exceptions are treated as policy violations.

## DECISION NEEDED

DECISION NEEDED: Should organization policy allow a centralized provider service account for non-interactive CI runs, or require per-user OAuth with delegated scopes for all production-adjacent operations?
