# Transactional Authorization Projection Sync — Design Candidate

**Status:** Design only; not implemented or approved for application migration.
**Scope:** Disposable PostgreSQL 16 prototype for SMARTEJ TECHNOLOGIES.
**Data:** Synthetic fixtures only. No production database or customer data.

## 1. Security boundary

Keep three responsibilities separate:

| Principal | Intended responsibility | Must not have |
|---|---|---|
| `smartej_policy_owner` | Execute policy helpers that read the private authorization projection | LOGIN, SUPERUSER, BYPASSRLS, role memberships, source-table access, projection writes, table ownership |
| Trusted backend writer role | Perform approved source-of-truth changes; transactionally maintain the projection | Client credentials; public RPC exposure; use as policy-helper owner |
| `authenticated` / `anon` | Client access subject to grants and RLS | Source authorization writes or direct projection access |

The exact backend role and its effective privileges must be verified in the actual hosting model. Do not assume a provider's built-in service role is least-privileged. If the only available writer identity has broad bypass privileges, record that as a hosting limitation and require an independently reviewed alternative; do not give those privileges to the helper owner.

## 2. Projection shape

- `private.user_access(user_id PRIMARY KEY, role, active)`
- `private.team_access(team_id, user_id, PRIMARY KEY(team_id,user_id))`

The projection contains authorization metadata only; never copy enquiry messages, contact details, notes, or audit payloads into it.

Helpers first require an active `user_access` row. Team access is then checked against `team_access`. Inactive users therefore fail closed even if stale membership rows remain. Team membership projection rows mirror active source memberships; inactive memberships are absent.

## 3. Transactional synchronization model

Use ordinary **SECURITY INVOKER** trigger functions, not SECURITY DEFINER helpers, for projection maintenance. The trusted backend transaction that changes source rows must also have the narrowly scoped projection DML privileges required by the triggers. Trigger functions must use a fixed empty search_path and fully qualified object names.

### Profile insert/update

Within the same transaction:
1. Upsert `private.user_access` from the new profile's user ID, role, and active flag.
2. Do not grant the profile user any ability to choose or change their own role.
3. If the transaction fails, both source and projection changes roll back.

### Profile delete

Prefer the application policy of deactivation rather than deletion. If deletion is ever supported, it must be a trusted operation and must remove the corresponding projection row in the same transaction. Foreign-key and retention behavior must be decided before implementation.

### Team-membership insert/update/delete

Within the same transaction:
1. For an active membership, upsert the (team_id,user_id) pair into `private.team_access`.
2. For an inactive membership or deletion, delete that pair from `private.team_access`.
3. User deactivation is enforced independently by `private.user_access.active = false`; stale membership rows cannot grant access to inactive users.

### Atomicity

The application must not expose a path that commits source authorization changes separately from projection changes. Trigger errors must abort the entire transaction. No asynchronous queue is acceptable for the authorization projection unless a separately designed fail-closed consistency barrier prevents access during lag.

## 4. Privilege and trigger rules

- The helper owner remains SELECT-only on projection tables.
- The backend writer receives only the source-table permissions needed by approved server operations and INSERT/UPDATE/DELETE on the two projection tables.
- Client roles receive no direct projection table privileges and no source authorization write privileges.
- Do not grant the helper owner membership in the writer role.
- Do not use `SET ROLE` to silently elevate trigger execution.
- Avoid SECURITY DEFINER projection-writer triggers. If the hosting environment makes an invoker-trigger model impossible, stop and design a separately reviewed writer principal; do not improvise elevated ownership.
- Keep the `private` schema out of PostgREST exposed schemas. Policy-helper EXECUTE grants needed by RLS are not permission to expose the functions as RPC APIs.
- Audit default privileges, inherited grants, ownership, schema CREATE/USAGE, function EXECUTE, and sequence privileges.

## 5. Required disposable tests before integration

1. Bootstrap source tables, projection tables, helper owner, writer, authenticated, and anon roles in a fresh PostgreSQL 16 database.
2. Assert the helper owner is NOLOGIN, NOSUPERUSER, NOBYPASSRLS, has no memberships, and has SELECT-only projection access.
3. Assert the writer is distinct from the helper owner and has only the documented privileges in the fixture.
4. Profile insert, role change, activation, and deactivation update the projection in the same transaction.
5. Membership insert, reassignment, deactivation, and deletion update the projection correctly.
6. Force a trigger failure and prove source and projection both roll back.
7. Run concurrent membership changes and verify no lost or duplicate authorization rows.
8. Test missing projection rows and inconsistent projection data fail closed.
9. Test founder, operations, assigned/unassigned agents, analyst, auditor, inactive user, anonymous user, cross-team boundaries, and notes.
10. Prove authenticated and anon cannot read or mutate projection tables or source authorization records.
11. Verify trigger functions cannot be invoked as public RPCs and the private schema is not API-exposed.
12. Run effective ACL/default-privilege/ownership checks and a separate PostgREST negative exposure test.

A passing fixture is a pattern proof only. It does not establish provider-specific production behavior.

## 6. Stop conditions

Do not integrate this design into `supabase/poc_schema_design.sql` until the complete disposable test suite passes and the trigger/writer permission model receives independent review. Keep `scripts/test-full-app-rls.sql` fail-closed. Do not merge, deploy, provision a cloud database, connect the browser prototype, or use real customer data without separate explicit founder approval.

## 7. Current known evidence

The isolated projection-helper fixture passed in GitHub Actions, but it bootstraps projection rows as a disposable database administrator and does not test synchronization. The full-application RLS owner gate remains blocked because the current helper ownership model is not yet least-privileged. This document proposes the next experiment; it is not evidence that the sync mechanism exists or works.
