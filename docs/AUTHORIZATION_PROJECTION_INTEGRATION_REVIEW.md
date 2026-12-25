# Authorization Projection Review — Integration Blockers

**Status: review-only; not production approval.**  
**Reviewed branch:** `feature/admin-dashboard-consolidated-preview`  
**Reviewed source:** `supabase/poc_schema_design.sql`, `supabase/enquiry_write_functions_draft.sql`, and `scripts/test-rls-projection-sync-candidate.sql`.

## What the current candidate demonstrates

The disposable candidate exercises profile INSERT, role/active UPDATE, team membership INSERT, team reassignment, membership deactivation/reactivation/deletion, profile key movement when no membership references the old key, profile deletion after memberships are removed, and transaction rollback. It also checks that the policy helper owner is read-only and separated from the trusted backend writer.

These are useful fixture-level checks only. They do not prove the application schema, actual RLS policies, Supabase Auth, PostgREST exposure, or provider grants are safe.

## Findings that must be addressed before integrating projections

1. **The application helpers still read source tables.** The five helpers in `poc_schema_design.sql` query `public.profiles` and/or `public.team_members`. They must be rewritten to read only `private.user_access` and `private.team_access`; merely changing their owner is not a safe fix because source-table RLS policies call the helpers.
2. **The candidate sync functions are SECURITY INVOKER.** This is intentional and avoids another privileged SECURITY DEFINER principal, but it means the trusted provisioning transaction must execute as a role with the exact source/projection grants. The candidate's `smartej_backend_writer` is a disposable fixture role, not a deployment-ready service identity. Define and review the real provisioning boundary before integrating.
3. **Profile deletion is constrained by the application foreign key.** `team_members.user_id` references `profiles.user_id` with `ON DELETE RESTRICT`. The candidate's profile-delete test first removes memberships. A real deprovisioning workflow must explicitly delete or deactivate all memberships and then deactivate/delete the profile in one trusted transaction; do not assume the profile trigger can clean child memberships after a DELETE that the FK rejects.
4. **Profile primary-key mutation is not a normal identity workflow.** The candidate tests moving a profile key only when no team membership references the old key. Keep auth user IDs immutable in normal operation; if account migration is ever required, specify a separate controlled migration that updates all references and both projections atomically.
5. **Membership synchronization needs broader edge coverage.** Add tests for changing `user_id`, duplicate/replayed writes, inactive profile + active membership, membership reactivation, profile deactivation followed by membership changes, and a reconciliation query that detects missing or orphaned projection rows.
6. **Concurrency has not been tested.** Add two-session tests for concurrent profile role/active updates and membership updates, with explicit locking/serialization expectations. A single-session SQL script cannot establish race safety.
7. **Actual application integration is still missing.** Add a disposable integration suite that applies the real application schema and actual RPC bodies, then tests RLS recursion, anon/authenticated isolation, cross-team access, inactive/revoked users, writer grants, audit atomicity, and stale-version transitions.
8. **The write RPCs are not yet split-owned in the actual application draft.** Assign the two write RPCs to a separate restricted owner only after their exact required table/column privileges and nested helper execution have been verified. Do not reuse the policy helper owner or the provisioning identity.
9. **PostgREST configuration is an external deployment gate.** Independently verify that `private` is not in exposed schemas and that no unintended RPC or table route is reachable. SQL grants alone do not prove API non-exposure.

## Required integration sequence

1. Keep the current fixture isolated; do not apply it to a live or shared database.
2. Specify the trusted provisioning identity and transactional profile/membership lifecycle operations.
3. Run the read-only reconciliation gate in `scripts/check-authorization-projection-consistency.sql` and add the missing edge/concurrency tests. The reconciliation script detects missing/orphaned profile rows, role/active mismatches, and missing/orphaned active-membership rows; it fails closed and never repairs data.
4. Refactor all five read helpers to use only the private projections, then verify exact grants and owner attributes.
5. Split the two write RPCs under a separate restricted owner and test their exact DML boundary.
6. Run disposable integration tests against the actual application schema and function bodies.
7. Independently verify Supabase Auth, PostgREST exposed schemas, provider roles/default privileges, backup/restore, and expert review.

**Release gate:** until all integration tests pass against the actual application schema and the external configuration checks are independently verified, the admin database remains a design draft. No production migration, real customer data, or paid provisioning is authorized by this review.


## Latest disposable CI evidence — 2026-12-25

Reviewed commit: `152d8b64ee33cbd47b65c082be5dd088eebf6600`.

- PASS — projection-backed helper integration (run `51743024609`): helper ownership, client direct-projection denial, founder/operations/agent scope, and inactive-user fixture checks. This is synthetic PostgreSQL evidence only.
- PASS — transactional projection sync candidate (run `51743024629`).
- PASS — projection RLS candidate (run `51743024642`).
- PASS — private projection owner candidate (run `51743024641`).
- PASS — PostgREST API exposure negative fixture (run `51743024687`); this is not a check of any deployed PostgREST configuration.
- PASS — static site checks (run `51743024692`).
- BLOCKED — full application SQL RLS disposable test (run `51743024631`): one or more SECURITY DEFINER helpers in the application schema still have a superuser/BYPASSRLS owner. The role-matrix results are diagnostic only and cannot be treated as security approval. The projection-backed helper fixture passing does not repair or replace the actual application schema.

The founder helper fixture previously failed because it incorrectly expected the founder to have a row in `private.team_access`. The test now checks the founder's intended access bypass through `can_access_enquiry`; the corrected disposable helper suite passes.


## CI evidence update — 2026-12-25

The founder helper fixture assertion was corrected so the founder bypass check does not incorrectly require an explicit team-membership row. On commit `152d8b64ee33cbd47b65c082be5dd088eebf6600`, the following disposable checks completed successfully: projection-backed policy helper integration, projection sync candidate, full-app projection RLS candidate, PostgREST API exposure negative fixture, SECURITY DEFINER owner fixture, private projection owner candidate, and static site checks. The full-application SQL/RLS disposable test still failed its SECURITY DEFINER owner gate; this remains a release blocker and must not be weakened.

A newer PR head `2b27f03a9d46458512b426ea99bd273443a9fb77` has fresh checks in progress. At the time of this note, PostgREST negative test, full-app projection RLS candidate, projection sync candidate, SECURITY DEFINER owner fixture, and static site checks completed successfully; the full-application SQL/RLS test completed with failure. Projection-backed helper integration, private projection owner candidate, and RLS projection candidate were still running. Do not infer their outcome until the runs finish.

These are isolated synthetic PostgreSQL/CI fixtures, not production Supabase verification. No live database was changed, and no merge or deployment occurred.
