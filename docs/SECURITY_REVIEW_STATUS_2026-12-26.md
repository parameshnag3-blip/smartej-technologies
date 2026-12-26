# SMARTEJ TECHNOLOGIES — Security Review Status

**Review date:** 26 December 2026  
**Candidate:** PR #65, `release-2027-01-01`  
**Disposition:** **SECURITY HOLD — NOT APPROVED FOR DATABASE EXECUTION, MERGE, OR PRODUCTION**

## Executive result

A source-level review of `supabase/migrations/202612240001_admin_foundation.sql` confirms that it is a development proof of concept, not a complete secure admin backend. The migration has useful baseline controls (RLS enabled, explicit client grants, no client grants/policies on audit storage, fixed empty search_path on the role helper, and authenticated-only helper EXECUTE grant), but the remaining issues are architectural and cannot be honestly closed by documentation or a green static CI run.

No SQL was executed. No database/provider project was created or accessed. No live data or credentials were used. No paid service was activated.

## Findings and disposition

| Area | Source-level finding | Required disposition |
|---|---|---|
| SECURITY DEFINER | `public.has_admin_role(text)` is SECURITY DEFINER. Its effective owner, inherited memberships, default privileges, and runtime RLS behavior depend on the target database. | Keep migration blocked until a least-privilege non-login owner and effective privileges are proven in a disposable target environment. |
| Function exposure | Function is in `public`; PUBLIC execute is revoked and authenticated execute granted. | Verify exposed-schema and PostgREST RPC behavior; prefer moving internal helpers to a non-exposed schema after checking provider support. |
| Founder bootstrap | Role definitions are seeded, but no trusted founder bootstrap or invitation/role lifecycle is implemented. | Implement a provider-authenticated, server-only, one-time bootstrap and audited role lifecycle before any admin login is offered. |
| Product attribution | INSERT/UPDATE policies permit NULL or caller-supplied self attribution; no trigger enforces immutable `created_by` or derives `updated_by`. | Implement database-enforced immutable creator and trusted updater; test direct SQL/API tampering. |
| Product-manager scope | Product-manager access is global. | Do not grant product-manager access until product/team/tenant ownership model and scoped RLS are defined and tested. |
| Protected product fields | Product-manager policy restricts some visibility/release values but does not establish a complete field-level authorization model. | Use least-privilege column grants or trusted server-side mutation functions and explicitly test protected-field changes. |
| Audit integrity | Client grants are absent, which is a useful baseline, but no trusted audit writer, actor derivation, transactional coupling, or append-only owner/trigger protections are implemented here. | Design and test one trusted writer with allowlisted metadata, atomic business/audit writes, and tamper resistance. |
| Migration repeatability | `CREATE TABLE IF NOT EXISTS` does not validate existing schema definitions; policy creation is not safely repeatable. | Add schema-drift assertions and a tested fresh-install/partial-failure/rerun/recovery strategy in disposable PostgreSQL. |
| Authorization matrix | The current migration does not prove the complete anon, unassigned, pending, suspended, role-specific, cross-user, and cross-team negative matrix. | Run SQL and API-level tests against synthetic identities and record evidence. |
| Operational security | No target provider configuration, backup/restore drill, monitoring, incident procedure, or independent SQL review evidence is available. | Complete these gates before production consideration. |

## Controls currently visible in the SQL (not a security certification)

- RLS is enabled on all five tables.
- Client grants are revoked before explicit authenticated grants are applied.
- No client grants or policies are provided for `audit_events`.
- `has_admin_role` uses an empty search_path and schema-qualified object references.
- PUBLIC function execution is revoked; authenticated users receive EXECUTE.
- Role membership checks require an active profile.

These are source-level observations only. They do not prove effective privileges, safe function ownership, PostgREST exposure, or resistance to privileged-role bypass.

## Safe next implementation sequence

1. Keep this migration unexecuted and the admin UI labelled as a prototype.
2. Decide and document product ownership scope (single founder-owned catalogue, team, or tenant model).
3. Design a non-exposed internal schema and least-privilege helper/writer ownership model.
4. Implement server-only founder bootstrap, invitation lifecycle, and role revocation.
5. Add database-enforced attribution invariants and protected-field controls.
6. Implement a trusted append-only audit writer.
7. Add schema drift/repeatability safeguards.
8. Run disposable PostgreSQL negative tests, then separately approved Supabase/PostgREST integration tests.
9. Obtain independent security review and record evidence.
10. Only then reconsider merge/deployment, with separate founder approval.

## Acceptance evidence required

No item below may be marked PASS without recorded output tied to the exact migration commit:

- [ ] Effective SECURITY DEFINER owner and privilege audit.
- [ ] Public/anon/authenticated direct function/RPC exposure tests.
- [ ] Founder bootstrap and invitation lifecycle tests.
- [ ] Immutable `created_by` and trusted `updated_by` tests.
- [ ] Product-manager scope and protected-field negative tests.
- [ ] Audit writer atomicity and tamper-resistance tests.
- [ ] Fresh install, rerun, drift detection, interruption and recovery tests.
- [ ] Full role/status/cross-user/cross-team authorization matrix.
- [ ] Backup/restore and operational recovery drill.
- [ ] Independent reviewer sign-off.

## Founder approval boundary

This review does not authorize project provisioning, SQL execution, secret creation, billing, real data, PR merge, or deployment. Keep the work at ₹0 and use synthetic data only. Any later consequential action requires separate explicit approval for its exact target and scope.

**Final status: NOT SECURELY COMPLETE. The migration remains NOT APPROVED FOR EXECUTION.**
