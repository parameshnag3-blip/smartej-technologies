# Enquiry SQL Security Review Notes (Static Review Only)

**Review status:** Preliminary source review; not a formal security audit.  
**Schema:** `supabase/poc_schema_design.sql`  
**Execution status:** The CI workflow executes this draft in an isolated PostgreSQL 16 service with synthetic fixtures and RLS role-isolation assertions. This is not a Supabase/PostgREST integration test. No Supabase project was created.

## Positive controls present in the draft

- RLS is enabled on the six listed application tables.
- Client grants are revoked before a narrow set of SELECT grants is applied.
- Client-side writes are not granted for enquiries, notes, profiles, memberships, or audit events.
- SECURITY DEFINER helper functions pin an empty search_path and schema-qualify referenced objects.
- Role and active-profile checks are part of the row policies.
- Enquiry agent reads are restricted by both assignment and active team membership.
- Analyst and auditor direct access to raw enquiry and audit data is denied in this draft.
- Enquiry team assignment is mandatory and the comments require trusted server-side intake routing.

## Remediation applied in the draft

- Moved all five RLS helper functions from `public` into a dedicated `private` schema.
- Revoked `PUBLIC` and `anon` privileges on that schema; granted `authenticated` schema USAGE and function EXECUTE for policy evaluation.
- Updated RLS policies to call the private-schema helpers.
- Updated static checks and the permission test plan to expect direct API/RPC calls to be denied.

This is a source-level mitigation only. It is effective against PostgREST RPC exposure only when the deployed API exposed-schema list excludes `private`.

## Issues to resolve before any database execution

### 1. Verify private schema is not API-exposed

The current draft moves policy helpers into a separate `private` schema, revokes PUBLIC/anon schema access, and grants authenticated USAGE/EXECUTE only so RLS policies can evaluate them. This reduces accidental PostgREST exposure only if the deployed API's exposed-schema list excludes `private`.

**Required action:** Explicitly confirm `private` is not in the PostgREST exposed schemas. Test authenticated direct RPC calls and verify they fail, while RLS policies still evaluate correctly. Do not assume the schema is hidden without checking API configuration.

### 2. SECURITY DEFINER ownership must be explicit and verified

A fixed `search_path` is a useful control, but it does not by itself make a SECURITY DEFINER function safe. Function ownership, owner privileges, schema CREATE privileges, default privileges, and RLS bypass behavior must be checked.

**Required action:** Use a dedicated least-privilege owner where practical; document the migration role and ownership transfer; verify effective grants and RLS behavior in a disposable database. Never rely on an assumed owner.

### 3. Direct helper calls may create information oracles

Functions such as `is_team_member(target_team)` and `can_access_enquiry(target_team, target_assignee)` return boolean results for caller-supplied identifiers. If callable through the API, repeated requests could reveal membership or authorization facts.

**Required action:** Test direct invocation with guessed team UUIDs and arbitrary assignee UUIDs. Prefer keeping policy helpers outside the exposed API schema. Ensure returned data cannot be used to enumerate sensitive records.

### 4. Confirm the API schema and default privileges

The SQL does not define the Supabase project's exposed schemas, API settings, or all database-wide default privileges. Table-level REVOKE statements do not prove that no other inherited or default privilege exists.

**Required action:** Inspect schema USAGE, function EXECUTE, default privileges, PUBLIC grants, and PostgREST exposed schemas in the disposable environment before enabling any client access. Confirm only the intended private schema is excluded from the API.

### 5. Runtime coverage and remaining unknowns

The CI workflow now executes the SQL in isolated PostgreSQL 16 and exercises selected RLS read boundaries using synthetic identities. This verifies the tested cases only. It does not establish Supabase Auth/PostgREST behavior, production ownership, policy performance, full trigger behavior, or every negative case.

**Required action:** Complete the API exposure and function-owner review, expand negative tests, and run a separate disposable Supabase/PostgREST integration test before any UI connection.

## Additional tests to add to the permission plan

- SEC-25: Call every helper function through the authenticated API/RPC surface; verify exposure matches the approved design.
- SEC-26: Attempt to infer membership by calling `is_team_member` with guessed team UUIDs; ensure no sensitive enumeration is possible.
- SEC-27: Attempt to infer enquiry access by calling `can_access_enquiry` with arbitrary team and assignee UUID pairs; verify the helper is not exposed as an unintended oracle.
- SEC-28: Inspect function owners, SECURITY DEFINER attributes, schema CREATE privileges, and effective grants; fail review if ownership is broader than approved.
- SEC-29: Inspect PostgREST exposed schemas and database default privileges; verify private helper schema is not API exposed.


### 6. Pin PostgREST exposure and schema ownership before provisioning

The repository currently has no Supabase CLI project configuration or deployed API settings to prove which schemas PostgREST exposes. The SQL alone cannot enforce that the `private` schema is excluded from the API.

**Required action before any project is connected:**
- Configure the API exposed-schema allowlist explicitly (for example, only `public` and any required built-in API schema); do not include `private`.
- Verify the live API settings match the checked-in deployment configuration.
- Ensure untrusted roles have no `CREATE` privilege on `private` or any schema used by SECURITY DEFINER functions.
- Review the owner of each SECURITY DEFINER function. Do not leave ownership to an assumed default migration role; document the intended no-login, least-privilege owner and prove it cannot write or administer unrelated objects.
- Inspect effective privileges and test policy evaluation under the actual authenticated role in a disposable database.

## Release decision

**Do not connect the admin UI to a database or deploy this design yet.** CI now confirms SQL execution and selected RLS role-isolation cases in disposable PostgreSQL 16. Still resolve API schema exposure and SECURITY DEFINER ownership, then test against a disposable Supabase/PostgREST environment. This note is a design review aid, not certification of security.
