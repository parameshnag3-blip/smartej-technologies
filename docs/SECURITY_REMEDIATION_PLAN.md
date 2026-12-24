# SMARTEJ TECHNOLOGIES — Next Security Remediation Plan

**Status:** Source review and disposable-test plan only. Not production approval.
**Budget:** ₹0. No cloud project, paid service, database provisioning, API connection, merge, or deployment is authorized by this document.
**Branch:** feature/admin-dashboard-consolidated-preview

## Latest CI evidence (2026-12-24)

The following GitHub Actions runs for commit `8553e888309a1d7c440b9ea90a46584247460fde` completed successfully:

- PostgREST API exposure negative test — push run `51624680526`; PR run `51624687621`.
  - Disposable PostgREST container initialized.
  - Synthetic public endpoint returned the expected fixture response.
  - Private RPC route was not exposed (404).
  - Private schema route was not exposed (404).
- RLS projection candidate — PR run `51624687663`; disposable PostgreSQL 16 test passed.
- SECURITY DEFINER owner verification — PR run `51624687629`; isolated synthetic owner/RLS checks passed.
- Static site checks — PR run `51624687643`; all listed validation and packaging steps passed.

These are isolated CI fixtures using synthetic data. The PostgREST fixture proves the tested configuration denies those private routes; it does **not** prove the actual Supabase project configuration, full production schema, real authentication, or every role/path is secure.

## Immediate decision

Do not apply either SQL draft to a live database. Current CI successes cover synthetic fixtures and selected isolated checks; they do not certify the full schema or any production Supabase environment.

## Findings requiring remediation

1. **Function-owner provisioning:** the schema draft does not create or assign a dedicated function owner, nor demonstrate the migration actor's effective privileges. Define a reproducible disposable-environment migration procedure, then inspect ownership and effective privileges after applying it.
2. **RLS helper design:** helper functions read tables whose policies call those helpers. The current isolated recursion experiment and projection candidate tests do not constitute production approval. Verify the final design has no recursion and no broad bypass privilege. Do not grant BYPASSRLS or table ownership merely to make tests pass.
3. **PostgREST exposure:** the new disposable PostgREST fixture passes for a synthetic configuration with `public` exposed and `private` excluded. The actual Supabase/PostgREST environment and the full list of helper RPCs, identities, and RLS behaviors remain untested. Keep any production API disconnected.
4. **Effective privileges:** enumerate direct and inherited privileges, role membership, relation and sequence ACLs, function EXECUTE, schema ownership, and default privileges for every migration/object-creating role.
5. **Trigger function:** verify owner, trigger-only invocation assumptions, table privileges, and absence of an exposed RPC path for `public.set_enquiry_updated_at()`.

## Safe next test sequence (synthetic data only)

- Build a disposable PostgreSQL 16 fixture that reproduces the complete draft schema, all policies, helper functions, trigger, and write-function drafts.
- Test anonymous, inactive, founder, operations, agent, analyst, auditor, and unassigned identities.
- Assert both permitted and denied rows/actions, including cross-team and cross-assignee access.
- Test note creation and status transitions, invalid transitions, stale versions, audit atomicity, rollback, and concurrent updates.
- Capture effective privileges for every relevant role and object; fail closed on unexpected grants or ownership.
- Extend disposable PostgREST tests to cover all helper RPC names, anonymous and authenticated callers, and normal RLS behavior. Do not use production secrets or real personal data.

## Acceptance gates

A gate is complete only when its automated test or recorded disposable-environment evidence exists and has been reviewed. Passing the current synthetic CI workflows is not evidence that all gates above are complete.

- [ ] Full-draft PostgreSQL fixture and role-boundary tests pass.
- [ ] Function-owner migration and effective-privilege audit pass.
- [ ] RLS design has no recursion and no broad bypass privilege.
- [ ] Write-function authorization, concurrency, and audit tests pass.
- [ ] Trigger ownership and execution review passes.
- [ ] Actual target-environment schema exposure and complete negative RPC/RLS tests pass.
- [ ] Independent security review completed.
- [ ] Founder separately approves any provisioning, API connection, migration, merge, or deployment.

## Current release decision

**NOT APPROVED** for production migration, real data, API connection, merge, or deployment. Continue only with source review and synthetic tests on the existing draft branch.
