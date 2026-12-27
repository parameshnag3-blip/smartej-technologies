# PR #65 Admin Foundation SQL — Static Security Review

**Reviewed:** 2026-12-25  
**Target:** `supabase/migrations/202612240001_admin_foundation.sql` in PR #65  
**Review type:** Source-level review of the proposed migration diff only.  
**Status:** NOT APPROVED for execution or production use. No SQL was executed and no database was provisioned.

## Scope and positive controls observed

- The migration is labelled development PoC only and requires separate founder approval.
- It enables RLS on the five created public tables.
- Client grants are revoked before narrow grants are applied.
- Client access to `audit_events` is not granted.
- Direct client writes to profiles and role assignments are not granted.
- The role-check helper pins an empty `search_path`, uses schema-qualified relations, and derives the actor from `auth.uid()`.
- Product-manager insert/update policies constrain publication state and visibility; deletion is founder-only.
- The migration is wrapped in a transaction.

These are useful controls, but they do not establish that the migration is safe to apply.

## Findings requiring remediation or proof

### Critical — SECURITY DEFINER ownership and effective privileges are unspecified

`public.has_admin_role(text)` is created as SECURITY DEFINER, but the migration does not assign it to a dedicated least-privilege NOLOGIN/NOINHERIT owner or verify the effective privileges of the actual migration executor. The function reads role tables and profile state. Before execution, define and verify the intended owner, schema/table privileges, RLS interaction, and ownership assumptions in a disposable PostgreSQL/Supabase-compatible environment.

### High — Role-management lifecycle is not implemented

The migration creates role tables and read policies, but provides no trusted invitation, bootstrap, role-assignment, suspension, revocation, or recovery operations. Do not infer that the presence of role tables provides a usable or secure admin identity system.

### High — Product update attribution and lifecycle invariants need stronger enforcement

The update policy permits a product manager to set `created_by` to NULL or their own user ID, and to set `updated_by` to NULL or their own user ID. It does not require `updated_by = auth.uid()` on every update, nor preserve the original creator. No trigger is included to set authoritative `updated_at`, `created_by`, or `updated_by` values. Add server/database-enforced attribution rules and test attempts to spoof or erase attribution.

### High — Product-manager scope is global, not ownership/team scoped

The policy grants product managers access to all product rows. If product managers are intended to be scoped by team, assignment, or ownership, this policy is broader than that model. Confirm the intended business rule and encode it in RLS before any real data is used.

### Medium — Audit event table is not yet a complete audit system

Client grants are correctly absent, but the migration does not define a trusted append-only writer, event schema allowlist, retention, integrity protection, or operational review. The table alone is not proof of immutable audit logging.

### Medium — Migration idempotency and lifecycle need explicit test coverage

Tables/indexes/seed rows use idempotent forms, but policies are created without drop/replace guards. Reapplying the migration to a partially initialized database may fail. Test clean install, interrupted/partial install recovery, and rerun behavior in a disposable environment.

### Medium — Role helper and policy behavior require full negative tests

Add tests for inactive/pending users, users with no role, multiple roles, role revocation, suspended users with existing sessions, direct RPC calls, anonymous access, and cross-role product access. Verify function execution is unavailable to PUBLIC/anon and only available to the intended authenticated role.

## Required pre-execution gates

1. Assign and verify a dedicated least-privilege owner for the SECURITY DEFINER helper; do not assume the default migration owner is acceptable.
2. Add authoritative database-side attribution and timestamp rules.
3. Decide whether product-manager access is global or scoped; encode and test the approved scope.
4. Implement trusted founder bootstrap and admin lifecycle operations separately, with no public self-registration.
5. Add append-only audit write path and test its integrity/atomicity.
6. Add clean-install, partial-install, rerun, privilege, RLS, and API negative tests in an isolated disposable environment.
7. Obtain independent security review before connecting any real user or customer data.

## Decision

**NOT READY to execute.** Keep this migration as an unexecuted development draft. No production project, credentials, real data, paid service, merge, or deployment is authorized by this review.
