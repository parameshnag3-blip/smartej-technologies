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


## Disposable fixture result — 2026-12-24

The isolated PostgreSQL 16 fixture at `scripts/test-rls-projection-candidate.sql`
now passes in GitHub Actions (run `51630974199`). It demonstrates the following
limited properties with synthetic identities:

- A `NOLOGIN`, non-`BYPASSRLS` helper owner can read only the two authorization
  projection tables.
- The helper owner has no membership in client roles, no business-table reads,
  no projection writes, and no retained `CREATE` privilege on the private schema.
- RLS helper calls produce the expected sample visibility for founder,
  operations, assigned agents, and an inactive identity.
- Authenticated clients cannot directly read the projection tables or mutate
  the source profile/team-membership tables in this fixture.

This is a **pattern proof only**, not validation of the full application.
The fixture seeds projection rows as the disposable database administrator;
it does not implement or test a trusted synchronization mechanism.

### Permission clarification

The fixture grants `EXECUTE` on policy helper functions to `authenticated`
because PostgreSQL must authorize function execution when RLS policies invoke
them. The `private` schema must remain excluded from PostgREST's exposed
schemas. This grant is not a substitute for API exposure testing, and the
helpers must not be treated as general-purpose RPC endpoints.

### Remaining integration work — do not skip

1. Design a separate trusted projection-maintenance path. It must synchronize
   role/active changes and team membership insert/update/delete in the same
   transaction as the source-of-truth change.
2. Keep projection maintenance privileges separate from helper read privileges.
   The helper owner must remain read-only and non-`BYPASSRLS`. A writer/trigger
   design must be independently least-privilege reviewed; do not simply grant
   the helper owner INSERT/UPDATE/DELETE or ownership of source tables.
3. Test rollback atomicity, concurrent membership changes, deactivation,
   missing projection rows, duplicate/inconsistent state, and reconciliation.
4. Extend the fixture to all six application tables and actual role matrix,
   including analyst, auditor, anonymous, cross-team and unassigned cases.
5. Integrate the pattern into the full application SQL only after the above
   tests pass. Keep `scripts/test-full-app-rls.sql` fail-closed meanwhile.

### Current CI interpretation

The full-application PostgreSQL 16 workflow failed at its explicit owner gate
(run `51630974201`): current `private` SECURITY DEFINER helpers are still
owned by a superuser or `BYPASSRLS` role in the disposable load. The role-matrix
results are diagnostic only. Do not weaken or remove that gate.

No production database, cloud service, customer data, merge, or deployment was
used or changed by these tests.


### Transactional sync permission finding — 2026-12-24

The first disposable PostgreSQL 16 run of
`scripts/test-rls-projection-sync-candidate.sql` failed on the profile
projection upsert with `permission denied for table user_access`. The
trigger was running as the trusted fixture writer, which had projection
INSERT/UPDATE/DELETE but no SELECT privileges. PostgreSQL also requires
SELECT on columns read by conflict handling and DELETE predicates.

The candidate fixture now grants the writer only key-column reads:
`user_access.user_id` and `team_access.team_id,user_id`. It explicitly
asserts that the writer cannot SELECT the authorization facts
`user_access.role` or `user_access.active`. The helper owner remains
read-only and separate; client roles still have no projection access.

This is a narrow disposable-test permission adjustment, not production
approval. Re-run the PostgreSQL 16 workflow and inspect every subsequent
failure before changing the fixture. The fixture still does not establish
concurrent-session safety, full application RLS, or production suitability.


### Follow-up disposable CI results — 2026-12-24

After replacing the profile projection upsert with UPDATE-then-INSERT, the
transactional sync candidate passed PostgreSQL 16 CI run
`51632357467`. The same commit also passed the standalone projection-owner
candidate (`51632357585`), the existing projection helper candidate
(`51632357439`), the PostgREST negative exposure test (`51632357449`),
and static-site validation (`51632357452`).

The full-application RLS workflow still fails closed in run
`51632357523`. Its exact blocker remains the SECURITY DEFINER owner gate:
one or more current functions in the `private` schema are owned by a
superuser or a `BYPASSRLS` role. Role-matrix output is diagnostic only and
must not be represented as passing security evidence.

The sync fixture's passing scope is limited to its synthetic PostgreSQL 16
schema and the tested insert/update/delete, profile active/role changes,
membership changes, and rollback probe. It does not prove concurrent-session
correctness, full-app role authorization, or production readiness. Keep the
full-app gate fail-closed and do not merge or deploy based on these candidate
results.


### Full-application owner-gate investigation — 2026-12-24

Inspected the current full-app disposable SQL and the source design. The
owner-gate failure is expected from the current design: all five
`private.*` SECURITY DEFINER policy helpers are created by the disposable
database administrator (the workflow's bootstrap superuser), and they query
`public.profiles` / `public.team_members` directly. Simply changing their
owner to a non-BYPASSRLS role is not a safe one-line fix: those source tables'
own RLS policies call the same helpers, so direct source-table reads by the
helper owner can re-enter the policy graph and recurse.

Do not solve this by granting BYPASSRLS, keeping a superuser owner, disabling
RLS, or weakening the fail-closed owner gate. The next implementation unit is
a new full-application disposable candidate that:
1. Creates the authorization projection and a distinct NOLOGIN,
   NOSUPERUSER, NOBYPASSRLS helper owner before helper functions are finalized.
2. Gives that owner SELECT only on the minimum projection columns/tables and
   no source/business-table access, writes, ownership, privileged membership,
   or retained CREATE.
3. Reworks the policy helpers to read only those projections, then assigns
   function ownership to the restricted helper owner.
4. Seeds or transactionally synchronizes the synthetic source/projection
   fixture, then re-runs all six identities plus cross-team, cross-assignee,
   notes, teams, profiles, memberships, and audit visibility assertions.
5. Keeps PostgREST negative exposure and transactional-sync checks as
   separate required gates.

Current CI evidence remains split: the isolated projection sync, projection
owner, helper pattern, PostgREST negative exposure, and static checks pass;
the full-app owner gate fails. The full app is therefore NOT security-approved.
No source schema or production design was changed in this investigation.


### Latest full-app candidate CI — 2026-12-24 (commit 686db6a)

The new full-application projection-backed candidate workflow passed in disposable PostgreSQL 16 CI. The standalone SECURITY DEFINER owner verification, transactional projection-sync candidate, projection helper candidate, private projection owner candidate, and PostgREST negative-exposure test also passed for this commit. Static site checks were still in progress when inspected.

The separate legacy full-application RLS workflow still failed its explicit owner gate. Its diagnostic output confirms that the six-identity role matrix ran, but one or more existing SECURITY DEFINER helpers in the original source design remain owned by a superuser or BYPASSRLS role. This is an intentional fail-closed result, not a successful full-app security test.

The passing projection-backed candidate is a separate synthetic candidate fixture. It does not replace or silently modify the original source design, and its current scope does not prove trusted projection synchronization integration, concurrent-session correctness, complete notes/audit behavior, PostgREST deployment configuration, or production security. Keep both results distinct. Do not weaken the legacy owner gate, merge, deploy, or connect real data on the basis of the candidate pass.


### Consolidated verification — 2026-12-24 (commit 7cc811c)

Current branch-head CI was re-queried after the expanded role-matrix change.
For commit `7cc811cd4a755b988889bedf5342b18938ac3546`:

- Static site checks: PASS.
- Transactional projection-sync disposable fixture: PASS.
- SECURITY DEFINER owner verification: PASS.
- Standalone RLS projection candidate: PASS.
- Full-application projection-backed candidate: PASS.
- Private projection-owner candidate: PASS.
- PostgREST API exposure negative fixture: PASS.
- Legacy full-application SQL/RLS workflow: FAIL-CLOSED.

The full-application candidate's role matrix now asserts visibility of
`teams`, `profiles`, and `team_members` for Founder, Operations Admin,
and Assigned Agent in addition to enquiry/note visibility. The fixture already
includes Auditor, Analyst, and Inactive identities with raw-data denial checks.
These are synthetic PostgreSQL 16 assertions only.

The legacy full-app failure was re-inspected from its job log. Its role matrix
runs diagnostically, then the explicit owner gate stops the job because the
five original SECURITY DEFINER helpers in `private` are owned by the
disposable bootstrap superuser. This is not a defect to suppress: the original
helper design reads RLS-protected source tables and cannot be made safe by a
simple owner reassignment. Keep this workflow failing closed until the
underlying application SQL is safely redesigned and retested.

### Remaining work before any release decision

1. **Database integration:** implement a trusted, least-privilege projection
   synchronization design in the full application fixture, not just the
   standalone synthetic sync fixture.
2. **Concurrency and consistency:** add two-session race tests for membership
   changes, profile deactivation/role changes, delete-vs-update, missing or
   stale projection rows, and reconciliation.
3. **Write-path authorization:** test all enquiry/note/status mutation paths,
   invalid transitions, stale versions, audit atomicity, and rollback under
   the projection-backed full-app design.
4. **API boundary:** run the exact schema against a disposable PostgREST
   service and verify exposed schemas, direct table access, helper-function
   RPC denial/allow-list, and anonymous access.
5. **Privileges:** inspect effective/inherited/default ACLs, function owners,
   EXECUTE grants, schema usage, sequence privileges, trigger invocation, and
   every role's least-privilege boundary.
6. **Browser QA:** manually test the static preview in Android Chrome using
   fictional sample data, including navigation, search, forms, export, backup,
   restore, and corrupted-localStorage recovery.
7. **Independent review:** obtain independent database/security review,
   privacy/retention decisions, and backup/restore evidence before real data.
8. **Release controls:** only after all above gates and separate founder
   approval may any merge, deployment, production database, paid service, or
   real customer/financial data be considered.

No item above is represented as completed merely because a candidate fixture
passes. No merge, deployment, production database, paid service, or real data
was used or changed.



### Latest CI verification — 2026-12-24 (commit 2537b5c)

The SQL delimiter defect in the projection-backed full-app candidate's
anonymous/client ACL assertion block was corrected in commit
`2537b5cdeb88b2cade4d89de7a5cefdc72569d6d`. The workflow results for that
commit were re-queried:

- Static site checks: PASS.
- SECURITY DEFINER owner verification: PASS.
- Standalone RLS projection candidate: PASS.
- Projection-backed full-app candidate, including anonymous table denial,
  authenticated no-direct-write checks, private-schema/helper restrictions,
  and private projection direct-access denial: PASS.
- Private projection-owner candidate: PASS.
- Transactional projection-sync candidate: PASS.
- PostgREST negative exposure fixture: PASS; public endpoint works while
  private RPC and private schema routes are denied.
- Legacy full-application SQL/RLS workflow: FAIL-CLOSED at the explicit
  SECURITY DEFINER owner gate. The log confirms the diagnostic role matrix
  ran, but original private helpers still have a superuser/BYPASSRLS owner.

The candidate passes are isolated synthetic PostgreSQL/PostgREST fixture
results. They are not evidence that the current application schema is safe
or that a deployed Supabase/PostgREST project is correctly configured.
The legacy owner gate remains intentionally blocking. No merge, deployment,
production database, paid service, or real customer data was used.


### Follow-up verification — 2026-12-24 (latest branch commit)

The transactional projection-sync fixture received a correction to its primary-key-mutation assertion block (commit `14a65ecc0f388e90302fd756cf762dad1016452e`). The preceding run exposed a malformed dollar-quote delimiter in that assertion; the SQL file was corrected from `DO $` / `END $;` to `DO $$` / `END $$;`.

**Verification status:** no GitHub Actions run was returned for the corrected commit at the time of this check, so the corrected fixture is **not yet verified as passing**. The earlier failed run must not be treated as evidence for the corrected version. The full-application RLS workflow remains intentionally fail-closed: its SECURITY DEFINER owner gate still detects privileged ownership in the legacy SQL draft. Do not weaken that gate or use the candidate fixture as production approval.

No production database, paid service, customer data, merge, or deployment was used.
