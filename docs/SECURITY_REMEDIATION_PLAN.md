# SMARTEJ TECHNOLOGIES — Next Security Remediation Plan

**Status:** Source review and disposable-test plan only. Not production approval.
**Budget:** ₹0. No cloud project, paid service, database provisioning, API connection, merge, or deployment is authorized by this document.
**Branch:** feature/admin-dashboard-consolidated-preview

## Immediate decision

Do not apply either SQL draft to a live database. The existing PostgreSQL CI success covers synthetic fixtures and selected isolated checks; it does not certify the full schema or Supabase/PostgREST runtime.

## Findings requiring remediation

1. **Function-owner provisioning:** the schema draft does not create or assign a dedicated function owner, nor demonstrate the migration actor's effective privileges. Define a reproducible disposable-environment migration procedure, then inspect ownership and effective privileges after applying it.
2. **RLS helper design:** helper functions read tables whose policies call those helpers. The current isolated recursion experiment uses a powerful BYPASSRLS owner; this is not approved for production. Evaluate safer alternatives in disposable PostgreSQL, including a minimal authorization table outside the policy dependency cycle or carefully scoped invoker/helper design. Do not grant BYPASSRLS or table ownership merely to make tests pass.
3. **PostgREST exposure:** the private schema allowlist and RPC denial checklist have not been executed against Supabase/PostgREST. Keep the API disconnected until a disposable API environment verifies anonymous and authenticated RPC denial and normal RLS behavior.
4. **Effective privileges:** enumerate direct and inherited privileges, role membership, relation and sequence ACLs, function EXECUTE, schema ownership, and default privileges for every migration/object-creating role.
5. **Trigger function:** verify owner, trigger-only invocation assumptions, table privileges, and absence of an exposed RPC path for public.set_enquiry_updated_at().

## Safe next test sequence (synthetic data only)

- Build a disposable PostgreSQL 16 fixture that reproduces the complete draft schema, all policies, helper functions, trigger, and write-function drafts.
- Test anonymous, inactive, founder, operations, agent, analyst, auditor, and unassigned identities.
- Assert both permitted and denied rows/actions, including cross-team and cross-assignee access.
- Test note creation and status transitions, invalid transitions, stale versions, audit atomicity, rollback, and concurrent updates.
- Capture effective privileges for every relevant role and object; fail closed on unexpected grants or ownership.
- Separately test PostgREST exposed schemas and negative RPC calls in a disposable Supabase/PostgREST environment. Do not use production secrets or real personal data.

## Acceptance gates

A gate is complete only when its automated test or recorded disposable-environment evidence exists and has been reviewed. Passing the current synthetic CI workflow is not evidence that all gates above are complete.

- [ ] Full-draft PostgreSQL fixture and role-boundary tests pass.
- [ ] Function-owner migration and effective-privilege audit pass.
- [ ] RLS design has no recursion and no broad bypass privilege.
- [ ] Write-function authorization, concurrency, and audit tests pass.
- [ ] Trigger ownership and execution review passes.
- [ ] Disposable PostgREST schema exposure and negative RPC tests pass.
- [ ] Independent security review completed.
- [ ] Founder separately approves any provisioning, API connection, migration, merge, or deployment.

## Current release decision

**NOT APPROVED** for production migration, real data, API connection, merge, or deployment. Continue only with source review and synthetic tests on the existing draft branch.
