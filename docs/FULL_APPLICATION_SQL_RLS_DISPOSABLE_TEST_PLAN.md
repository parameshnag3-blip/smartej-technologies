# Full-application SQL/RLS disposable test plan

**Status:** Test specification only. No full-schema test is claimed as executed.
**Target:** supabase/poc_schema_design.sql on the PR branch.
**Environment:** Fresh, isolated PostgreSQL 16 database/container with synthetic identities only.
**Prohibited:** Production, Supabase project, real user/customer data, cloud provisioning, credentials, or paid services.

## Purpose

The existing authorization-projection candidate fixture tests a separate proposed helper pattern. It does not execute the application SQL draft. This plan closes that evidence gap by running the current application SQL in a clean disposable PostgreSQL environment and exercising the actual table policies, grants, helpers, and trigger.

## Harness prerequisites

1. Start a fresh PostgreSQL 16 instance that is destroyed after the run. Fail if the database is not explicitly marked disposable.
2. Create only the minimum Supabase-compatible test scaffolding: auth.users, auth.uid(), and the anon / authenticated roles. Use fixed synthetic UUIDs.
3. Enable required extensions available in the disposable image; do not connect to any external service.
4. Execute the exact checked-out supabase/poc_schema_design.sql with stop-on-error enabled. Record the tested Git SHA and file SHA.
5. Run every assertion in a transaction where practical, then destroy the database regardless of pass/fail.

## Required authorization matrix

| Actor | Expected access |
|---|---|
| Founder admin | All teams and enquiries; raw audit events only under the current founder-only policy |
| Operations admin | Enquiries in active teams where membership is active |
| Enquiry agent | Only enquiries assigned to that actor and in an active team |
| Auditor | No direct rows from enquiries, enquiry_notes, team_members, or audit_events |
| Read-only analyst | No direct rows from enquiries, enquiry_notes, team_members, or audit_events |
| Inactive user | No protected business rows, including stale-session attempts |
| Anonymous | No protected table access |

Test both positive and negative cases, including cross-team membership, inactive membership, inactive profile, unassigned enquiry, another agent's assignment, and null/invalid identity claims.

## Mandatory SQL assertions

- RLS is enabled on every application table.
- No client INSERT/UPDATE/DELETE grants or policies exist on protected source tables.
- Auditor and analyst cannot SELECT raw enquiry, note, membership, or audit data (including zero-row and privilege-denial behavior).
- No unintended PUBLIC or anon EXECUTE on SECURITY DEFINER helpers.
- Helper ownership, role membership, BYPASSRLS, schema CREATE/USAGE, table privileges, and effective grants are explicitly inspected.
- The current application helpers are tested for RLS recursion; any infinite-recursion policy error or equivalent failure is a hard failure, not a warning.
- Trigger behavior updates updated_at server-side; client roles cannot invoke the trigger function as an RPC.
- Policies fail closed for missing, malformed, inactive, or unknown users.
- Search paths are fixed and object references schema-qualified.

## Important design decision

Do not silently substitute the standalone private.user_access / private.team_access projection candidate for the current application SQL. The candidate has no production-grade transactional synchronization mechanism. If the current SQL fails from recursive policy evaluation, record the failure and design a separate source-of-truth + transactional projection-sync proposal; do not patch around it by granting broad source-table access.

## Evidence report format

For each run record: tested commit SHA, SQL file SHA, PostgreSQL version, exact command, test case, expected result, observed result, exit code, and log artifact. Separate:
- authored test cases;
- tests actually executed;
- tests passed;
- tests skipped or blocked.

A successful disposable test is not a Supabase/PostgREST integration test, independent security review, or production security certification.

## Release gate

The full application SQL/RLS gate remains **OPEN** until the exact current SQL draft passes the matrix above and a reviewer examines the evidence. No backend provisioning, API connection, real-data use, merge, or deployment is authorized by this document.