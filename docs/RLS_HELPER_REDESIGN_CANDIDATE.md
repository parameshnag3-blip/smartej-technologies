# RLS Helper Redesign — Candidate for Disposable Testing

**Status:** Architecture proposal only. Not approved for migration or production.
**Cost / environment:** ₹0 source-only work. No database or API provisioned. Synthetic data only.
**Related blockers:** SECURITY DEFINER owner, RLS recursion, effective privileges, PostgREST exposure.

## Why the current design is blocked

The current helpers query `public.profiles` and `public.team_members`, while policies on those same tables call the helpers. A SECURITY DEFINER owner that remains subject to RLS can recurse. The existing recursion experiment avoids that by using a `BYPASSRLS` owner; that powerful role is not accepted as a production solution.

## Candidate to test: private authorization projection

Test a narrowly scoped authorization projection in the non-exposed `private` schema:

- `private.user_access`: one row per user containing only user ID, active flag, and role.
- `private.team_access`: one row per active user/team membership.
- Keep these tables outside PostgREST exposed schemas and enable no client table grants.
- Do not add RLS policies to these internal projection tables; access them only through narrowly scoped functions.
- The helper-function owner receives only SELECT on these two projection tables and EXECUTE on the minimum required identity function. It receives no BYPASSRLS, no table ownership, no CREATE outside its tightly controlled deployment step, no membership in privileged roles, and no access to enquiry contents or audit data.
- Client roles receive no schema/table access to the projection tables. Do not grant direct EXECUTE to client roles for helper RPC use; validate the exact PostgreSQL permission requirements for policy evaluation in a disposable fixture before relying on this model.
- A trusted server-side provisioning path maintains projection rows transactionally when profiles or memberships change. Clients must never be able to write these rows or set their own role/team access.
- Fail closed if projection data is missing, duplicated, stale, or inconsistent. Add reconciliation tests comparing the source-of-truth admin records with the projection.

The purpose is to remove policy-helper reads from the same RLS-protected tables whose policies invoke those helpers, without giving the helper owner broad RLS bypass.

## Required disposable PostgreSQL 16 tests

1. Reproduce all six current tables, the full policy set, both write functions, and the trigger.
2. Create the proposed projection tables and a least-privileged NOLOGIN owner. Assert `rolbypassrls = false`, no role memberships, no ownership of public business tables, and only expected SELECT/EXECUTE privileges.
3. Exercise founder, operations, agent, analyst, auditor, inactive, unassigned, and anonymous identities.
4. Test cross-team and cross-assignee denial for enquiries and notes.
5. Test projection update, deactivation, membership removal, missing-row fail-closed behavior, and source/projection mismatch.
6. Test note/status writes, invalid transitions, stale versions, rollback/audit atomicity, and concurrent updates.
7. Enumerate direct and inherited ACLs, default privileges, function EXECUTE, schema grants, sequences, and ownership.
8. Verify trigger behavior and that its function cannot be called as an RPC.
9. Keep the PostgREST exposure and negative-RPC tests as a separate API gate.

## Decision rules

- This is a candidate, not a chosen production architecture.
- Do not modify the existing SQL drafts to use this design until the disposable tests prove the permission model works without BYPASSRLS and without recursion.
- Do not weaken tests to make the candidate pass.
- Do not connect the browser prototype to this design.
- Production migration, Supabase provisioning, API exposure, real data, merge, and deployment remain blocked pending independent review and separate founder approval.

## Acceptance outcome

The candidate passes only if all role-boundary tests pass, the helper owner has no BYPASSRLS and no broad privileges, recursion is absent, source/projection consistency is enforced, and negative API exposure tests pass in a disposable PostgREST environment.
