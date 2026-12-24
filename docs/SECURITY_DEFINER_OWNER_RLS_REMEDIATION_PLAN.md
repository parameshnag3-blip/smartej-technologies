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
