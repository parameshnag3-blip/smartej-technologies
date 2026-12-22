# Trusted Enquiry API — Security Review Notes

**Status:** Review findings only; no production deployment or cloud project.
**Scope:** Static review of `poc_schema_design.sql`, `enquiry_write_functions_draft.sql`, and the disposable PostgreSQL test harness.
**Decision:** Keep this API draft-only. Do not connect the browser admin preview or apply these SQL files to a live database.

## Findings

### 1. SECURITY DEFINER owner is a release blocker
Both write functions use `SECURITY DEFINER`. Their effective authority is the function owner's authority, not the caller's. Before implementation approval, use a dedicated NOLOGIN owner with only the exact table privileges needed, verify it does not own protected tables or bypass RLS, and inspect effective privileges in a disposable Supabase project. Do not assume the migration owner is safe.

### 2. Private schema must remain outside PostgREST
The write functions grant EXECUTE to `authenticated`, while the private schema grants USAGE to authenticated for policy helper evaluation. This is acceptable only if `private` is not in the project's PostgREST exposed-schema list. Verify this setting and test the actual REST/RPC boundary. SQL grants alone do not prove API non-exposure.

### 3. Missing-identity and transaction atomicity tests remain required
The current SQL harness covers scoped writes, stale versions, inactive users, analyst denial, invalid transitions, and direct-table write grants. Add explicit tests for:
- Authenticated database role with an empty/missing `request.jwt.claim.sub` receives `authentication_required`.
- Failed note/status operations leave both business rows and audit rows unchanged.
- Successful operations create exactly one audit event in the same transaction.
- A failure while inserting the audit row rolls back the preceding business mutation.
- Concurrent requests using the same expected version cannot both commit.

### 4. Assignment operation is not implemented
The design describes assignment/reassignment, but no trusted assignment function exists. Do not add a generic update endpoint. A future function must lock the enquiry, validate active team membership and active assignee, compare expected version, update only `assigned_to`, increment version once, and append one audit event atomically. Agent callers must be denied.

### 5. Public intake remains intentionally absent
Do not expose anonymous insert access. A future intake handler needs server-selected team, strict field validation, abuse/rate limiting, privacy notice/consent, retention rules, and operational ownership.

### 6. Reporting roles need a separate redacted projection
Analyst and auditor currently have no raw-table access. Preserve that boundary. Any reporting feature should use a field-allowlisted, team-scoped view or trusted endpoint with tests proving sensitive contact/message fields are excluded.

## Safe next implementation order

1. Add missing-identity, rollback, and audit-count assertions to disposable PostgreSQL tests.
2. Add assignment function design and negative/positive test matrix; do not implement until role policy is approved.
3. Add an API-boundary test plan for PostgREST schema exposure and RPC denial.
4. Obtain independent review of function ownership, grants, and RLS behavior.
5. Only after explicit approval, provision a disposable Supabase project and run integration tests.

## Explicit non-actions

No credentials, live data, cloud resources, paid services, public intake, production deployment, PR merge, or role changes are authorized by this review.
