# SECURITY DEFINER Owner and RLS Recursion Remediation Plan

Status: design/review plan only. No production database or migration has been changed.

## Current confirmed finding

The disposable full-application SQL test loads the current schema and fixtures, then intentionally fails its least-privilege owner gate: the five `private.*` SECURITY DEFINER helpers are created by the migration/test session and therefore owned by PostgreSQL's superuser role in this harness. The helper bodies also query `public.profiles` and `public.team_members`, whose RLS policies call the same helpers. A superuser-owned function can mask that recursion in a disposable test; changing ownership to an ordinary role without redesigning the helper data path may expose recursion or permission failures.

## Required target design

1. Create a dedicated `NOLOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOINHERIT NOBYPASSRLS` function-owner role in a separately reviewed migration.
2. Do not make this role a member of any application or privileged role. Do not grant it broad table ownership or write privileges.
3. Move policy lookup inputs into private, minimal authorization projection tables (for example, user active/role and active team membership). Keep these tables outside PostgREST-exposed schemas and deny API roles direct access.
4. Populate/update projections only through trusted server-side provisioning and membership workflows. The same transaction must update source records and projections; add consistency checks and a rebuild procedure before relying on them.
5. Grant the dedicated function owner only the required SELECT privileges on those private projection tables. Keep those tables free of policies that call the same helpers; the helper must not query RLS-protected source tables.
6. Change helper bodies to read only the private projections. Use a fixed empty search_path and fully qualified object names. Revoke default PUBLIC execution and grant only the minimum required execution for RLS policy evaluation.
7. Explicitly transfer each helper to the dedicated role after creation, then assert its owner is that role and that the role has neither SUPERUSER nor BYPASSRLS.
8. Review `public.set_enquiry_updated_at()` separately: keep it non-client-callable, fixed search_path, and confirm trigger execution rights/owner behavior. It is not an authorization helper.
9. Test under actual `anon` and `authenticated` roles in disposable PostgreSQL 16, including recursion, missing projection rows, inactive users, cross-team isolation, role changes, membership revocation, and projection rollback consistency.
10. Do not infer Supabase/PostgREST production safety from plain PostgreSQL smoke tests. Confirm actual auth integration, exposed schemas, grants, service-role boundaries, MFA, backups, and independent security review separately.

## Required test outcomes

- Every exposed application table has RLS enabled.
- Founder and operations users see only their authorized team scope; agents see only assigned enquiries in active teams.
- Auditor and analyst cannot read raw enquiry/note/membership/audit data.
- Inactive or revoked users see no protected rows.
- All SECURITY DEFINER helpers are owned by the dedicated non-superuser, non-BYPASSRLS role.
- Helper execution does not recurse through RLS-protected source tables.
- Client roles cannot read projection tables or mutate source/projection data directly.
- Any failed assertion blocks security approval.

## Explicit non-goals

This document does not change the SQL design, provision cloud infrastructure, connect a live database, introduce real customer data, or authorize a merge/deployment. The existing SQL remains a design draft and must not be run against production.


## Additional ownership separation required (review finding, 2026-12-25)

The seven SECURITY DEFINER routines must not automatically share one owner role. Their privileges and trust boundaries differ:

### A. Read-only policy helper owner

The five RLS policy helpers are:

- `private.current_admin_role()`
- `private.is_active_admin()`
- `private.is_founder_admin()`
- `private.is_team_member(uuid)`
- `private.can_access_enquiry(uuid, uuid)`

Use a dedicated `NOLOGIN NOINHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS` owner with only schema USAGE and SELECT on the minimal private authorization projections. It must not own application tables, read the RLS-protected source tables, or write projection rows.

### B. Trusted write-function owner

The two write routines are:

- `private.add_enquiry_note(uuid, text)`
- `private.transition_enquiry_status(uuid, public.enquiry_status, text, integer)`

They require narrowly scoped write privileges on business tables and audit records. They therefore must not be owned by the read-only policy-helper role. Design a separate non-login, non-superuser, non-BYPASSRLS write-function owner (or replace these SECURITY DEFINER functions with a trusted server-side API). Grant only the exact table/column operations required, and test that the owner cannot change profiles, roles, team membership, or authorization projections. Do not grant broad table ownership or blanket DML.

### C. Projection synchronization trust boundary

The projection candidate test currently seeds `private.user_access` and `private.team_access` from source rows inside a disposable fixture. This proves a read-path candidate only; it does not implement ongoing synchronization.

Before any use, design and test a trusted synchronization mechanism that:
- updates source records and projections atomically;
- handles profile activation/deactivation, role changes, team membership activation/revocation, deletes, and transaction rollback;
- cannot be invoked by anon/authenticated clients;
- prevents either owner role from directly modifying authorization source-of-truth records;
- includes reconciliation checks and a safe rebuild process;
- demonstrates that revocation takes effect immediately for subsequent statements/sessions.

Do not treat a one-time projection copy in a test as production synchronization.

### D. Required verifier changes

The current owner verifier's expectation that all seven private SECURITY DEFINER routines belong to one role is too coarse for this split. Update it to assert exact ownership per function group, each role's attributes and memberships, the read-only role's projection-only SELECT boundary, and the write role's exact least-privilege grants. The synthetic owner-verification fixture must model both roles. Keep the full-application owner gate fail-closed until the actual schema and all seven function owners meet these assertions.

### E. Current status

The projection-backed five-helper candidate workflow passing is not evidence that the application schema has been migrated to that design. The current full-application SQL/RLS workflow still fails because its loaded application draft creates the five policy helpers under the superuser test session. The remediation remains design-only; no live database, customer data, cloud project, merge, or deployment is authorized by this document.


## Verification update — 2026-12-25 (latest owner-check batch)

The synthetic split-owner verifier and projection candidate checks passed on commit
`1559d4eaa07efd35cf2b978291dd6e7195d949d1`. The full application RLS test
still fails its owner gate: the actual five policy helpers in
`supabase/poc_schema_design.sql` are still created without transferring them
to the dedicated policy owner, and they still read `public.profiles` /
`public.team_members` directly. Merely changing their owner would not be a
safe fix because those source tables are themselves protected by policies
that call the helpers, creating an RLS recursion / privilege-design risk.

The two write RPCs in `supabase/enquiry_write_functions_draft.sql` also remain
design-only and have not been assigned their dedicated write owner in the
actual schema draft. The synthetic owner fixture passing proves only that the
verifier can check the intended split; it does not prove the application SQL
uses it.

**Blocking work before this can be considered security evidence:**
1. Implement private authorization projection tables and trusted, atomic
   synchronization for profile activation/role changes and team membership
   insert/update/delete, including rollback, concurrent updates, revocation,
   and reconciliation.
2. Refactor all five read helpers to query only those projections; ensure
   projection tables cannot be read or modified by API client roles and that
   policy owner has only SELECT on them.
3. Assign the two write RPCs to a separate NOLOGIN/NOINHERIT writer role with
   only the exact grants required by their reviewed bodies; do not grant
   source identity/membership or projection DML.
4. Extend disposable integration tests to exercise the actual application
   migration and RPC bodies, not just synthetic role fixtures.

Until these blockers are resolved and the actual full-app test passes, this
schema remains an unapproved design draft. Do not apply it to production.


## Verification gap — write RPC bodies are not loaded by the full-app workflow (2026-12-25)

A direct inspection of `.github/workflows/full-app-rls-disposable.yml` and
`scripts/test-full-app-rls.sql` confirms that the current full-app test loads
`supabase/poc_schema_design.sql` and
`supabase/projection_backed_policy_helpers_draft.sql`, but does **not** load
`supabase/enquiry_write_functions_draft.sql`. Therefore the passing full-app
RLS workflow does not execute or validate either write RPC body, its
SECURITY DEFINER owner, its function-level grants, its transactional audit
behavior, or its stale-version/concurrency checks.

The write RPC draft currently revokes execution from PUBLIC/anon/authenticated
and then grants EXECUTE to `authenticated`; this grant pattern and the
function's broad row-lock/update/audit behavior require a dedicated least-
privilege writer-owner design and actual disposable tests before approval.
Do not describe the existing full-app workflow as coverage of these RPCs.

Required next test work:
1. Load the write-function draft only after its dependencies and dedicated
   writer role/grants are defined in a disposable test setup.
2. Assert exact owner attributes and membership, function EXECUTE grants,
   and that the writer cannot alter profiles, roles, team membership, or
   authorization projections.
3. Exercise unauthenticated/inactive/out-of-scope callers, allowed and
   denied status transitions, invalid notes, stale versions, concurrent
   transitions, and rollback atomicity between business writes and audit
   events.
4. Verify private schema non-exposure through the actual intended API
   configuration; SQL EXECUTE grants alone do not establish PostgREST
   reachability or non-reachability.

This is a test-coverage finding, not a claim that either RPC has been
exploited. The write RPCs remain draft-only and must not be applied to a live
database.
