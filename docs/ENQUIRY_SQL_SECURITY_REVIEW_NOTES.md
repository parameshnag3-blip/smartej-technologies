# Enquiry SQL Security Review Notes (Static Review Only)

**Review status:** Preliminary source review; not a formal security audit.  
**Schema:** `supabase/poc_schema_design.sql`  
**Execution status:** Not parsed or executed by PostgreSQL. No Supabase project was created.

## Positive controls present in the draft

- RLS is enabled on the six listed application tables.
- Client grants are revoked before a narrow set of SELECT grants is applied.
- Client-side writes are not granted for enquiries, notes, profiles, memberships, or audit events.
- SECURITY DEFINER helper functions pin an empty search_path and schema-qualify referenced objects.
- Role and active-profile checks are part of the row policies.
- Enquiry agent reads are restricted by both assignment and active team membership.
- Analyst and auditor direct access to raw enquiry and audit data is denied in this draft.
- Enquiry team assignment is mandatory and the comments require trusted server-side intake routing.

## Issues to resolve before any database execution

### 1. Helper functions are callable by authenticated clients

The draft explicitly grants EXECUTE on `current_admin_role()`, `is_active_admin()`, `is_founder_admin()`, `is_team_member(uuid)`, and `can_access_enquiry(uuid, uuid)` to the `authenticated` role. These functions are used by RLS policies, but because they are in the `public` schema they may also be exposed as callable RPC endpoints in a Supabase/PostgREST configuration that exposes that schema.

**Required action:** Decide whether helper functions should live in a non-API-exposed schema with tightly controlled schema/function privileges, or whether the API exposure configuration explicitly excludes them. Verify with actual PostgREST configuration and authenticated test calls. Do not assume function EXECUTE grants are hidden from clients.

### 2. SECURITY DEFINER ownership must be explicit and verified

A fixed `search_path` is a useful control, but it does not by itself make a SECURITY DEFINER function safe. Function ownership, owner privileges, schema CREATE privileges, default privileges, and RLS bypass behavior must be checked.

**Required action:** Use a dedicated least-privilege owner where practical; document the migration role and ownership transfer; verify effective grants and RLS behavior in a disposable database. Never rely on an assumed owner.

### 3. Direct helper calls may create information oracles

Functions such as `is_team_member(target_team)` and `can_access_enquiry(target_team, target_assignee)` return boolean results for caller-supplied identifiers. If callable through the API, repeated requests could reveal membership or authorization facts.

**Required action:** Test direct invocation with guessed team UUIDs and arbitrary assignee UUIDs. Prefer keeping policy helpers outside the exposed API schema. Ensure returned data cannot be used to enumerate sensitive records.

### 4. Confirm the API schema and default privileges

The SQL does not define the Supabase project's exposed schemas, API settings, or all database-wide default privileges. Table-level REVOKE statements do not prove that no other inherited or default privilege exists.

**Required action:** Inspect schema USAGE, function EXECUTE, default privileges, PUBLIC grants, and PostgREST exposed schemas in the disposable environment before enabling any client access.

### 5. Runtime behavior is still unknown

The source-level review cannot establish SQL syntax validity, policy recursion behavior, performance, trigger operation, or actual role behavior.

**Required action:** Run a reviewed migration in a disposable local PostgreSQL/Supabase environment with synthetic identities only; add automated positive and negative RLS integration tests before any UI connection.

## Additional tests to add to the permission plan

- SEC-25: Call every helper function through the authenticated API/RPC surface; verify exposure matches the approved design.
- SEC-26: Attempt to infer membership by calling `is_team_member` with guessed team UUIDs; ensure no sensitive enumeration is possible.
- SEC-27: Attempt to infer enquiry access by calling `can_access_enquiry` with arbitrary team and assignee UUID pairs; verify the helper is not exposed as an unintended oracle.
- SEC-28: Inspect function owners, SECURITY DEFINER attributes, schema CREATE privileges, and effective grants; fail review if ownership is broader than approved.
- SEC-29: Inspect PostgREST exposed schemas and database default privileges; verify private helper schema is not API exposed.

## Release decision

**Do not execute this SQL or connect the admin UI to a database yet.** First resolve helper-function API exposure and ownership, then perform SQL parsing/runtime and RLS integration tests in a disposable environment. This note is a design review aid, not certification of security.
