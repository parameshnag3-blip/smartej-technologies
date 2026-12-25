# Enquiry write RPC least-privilege review and disposable test plan

Status: design/review only. No migration is approved or executed. Synthetic fixtures only; never use production credentials or customer records.

## Scope

This plan covers only:
- `private.add_enquiry_note(uuid, text)`
- `private.transition_enquiry_status(uuid, public.enquiry_status, text, integer)`

The current draft is not loaded by the full-app RLS workflow. Do not add it to that workflow until the isolated harness below is implemented and reviewed. A passing scope guardrail is not evidence that either function is safe.

## Trust-boundary decision

Prefer a trusted server-side application API that authenticates the caller and invokes narrow database operations. If SECURITY DEFINER RPCs are retained, use a dedicated `NOLOGIN NOINHERIT NOSUPERUSER NOCREATEDB NOCREATEROLE NOREPLICATION NOBYPASSRLS` writer owner, separate from the read-only RLS policy-helper owner.

The writer role must not:
- own application tables or schemas;
- be a member of postgres, service-role, table-owner, or other privileged roles;
- change profiles, active flags, roles, team membership, authorization projections, or policy configuration;
- create objects, alter schema, bypass RLS, or grant privileges.

## Privilege inventory to validate before assigning ownership

The draft bodies currently read `auth.uid()`, `public.profiles`, `public.enquiries`, and call `private.can_access_enquiry(uuid, uuid)`. The note routine inserts `public.enquiry_notes` and `public.audit_events`. The transition routine updates `public.enquiries.status`, `resolution_reason`, and `version`, then inserts `public.audit_events`.

Build an explicit privilege matrix from the actual table definitions, constraints, triggers, and RLS policies before writing GRANT statements:
- Schema USAGE only on schemas required to resolve the fully-qualified objects.
- EXECUTE only on `auth.uid()` and the reviewed read-only authorization helper, as required.
- SELECT only on the minimum caller/enquiry columns needed for authorization and row locking.
- INSERT only on the exact columns required in enquiry_notes and audit_events.
- UPDATE only on status, resolution_reason, and version for enquiries; do not grant broad UPDATE if column grants suffice.
- No DELETE, TRUNCATE, REFERENCES, TRIGGER, CREATE, ownership, or role membership.
- Confirm sequence/identity privileges and trigger execution requirements explicitly; do not solve failures with broad grants.
- Confirm the function owner remains subject to the intended RLS policies. Never use BYPASSRLS or superuser ownership as a workaround.

The current function bodies use `SELECT ... FOR UPDATE` on enquiries and rely on an authorization helper. Validate that the writer owner can lock the row and evaluate access without granting access to unrelated rows or causing RLS recursion. If this cannot be proven cleanly, replace SECURITY DEFINER with a trusted server-side API rather than broadening privileges.

## Required disposable PostgreSQL 16 tests

Use a fresh isolated database and synthetic identities, teams, enquiries, notes, and audit rows. Run the tests as the actual function owner and as anon/authenticated callers. Record exact SQL, role attributes, grants, and results.

### Identity and scope
1. No JWT subject: both functions deny.
2. Unknown subject: deny.
3. Inactive profile: deny.
4. Active caller outside the enquiry team/assignment scope: deny without disclosing whether the enquiry exists.
5. Caller with valid team/assignment scope: only permitted operation succeeds.
6. Revoke membership or deactivate the caller, then verify the next statement denies access.

### add_enquiry_note
1. Null, empty, whitespace-only, and over-limit note text: deny.
2. Valid note: exactly one note and one matching audit event are created.
3. Force audit insert failure: note insert rolls back.
4. Force note insert failure: no audit event remains.
5. Verify caller cannot spoof author_user_id, audit actor, or target identifiers through supplied fields.
6. Verify duplicate/retry behavior is understood and does not silently create unintended duplicate notes.

### transition_enquiry_status
1. Verify each allowed transition and each disallowed transition.
2. Only founder/operations roles can reopen resolved enquiries, and a non-empty reason is required.
3. Resolution requires in_progress source state and a non-empty reason.
4. Null, zero, negative, and stale expected_version values deny.
5. Two concurrent transitions using the same expected_version: at most one succeeds; the other receives stale-version/serialization denial.
6. Force audit insert failure: status, resolution reason, and version all roll back.
7. Verify version increments exactly once and audit metadata records matching before/after values.
8. Verify callers cannot modify unrelated enquiry fields through the routine.

### Privilege isolation
1. Writer cannot INSERT/UPDATE/DELETE profiles, roles, team_members, user_access, or team_access.
2. Writer cannot grant roles, create objects, alter policies, or read unrelated protected data.
3. anon and authenticated cannot directly mutate business tables or call private routines through the API.
4. Private schema is absent from actual PostgREST exposed schemas; verify with the intended API configuration, not only SQL grants.
5. Confirm no unintended PUBLIC EXECUTE remains and function ACLs are exact.
6. Confirm both functions have fixed empty search_path and all object references are schema-qualified.
7. Confirm owner attributes and role memberships exactly match the approved matrix.

## Acceptance gate

Do not call the RPCs validated until:
- the least-privilege owner and complete grants are implemented in a disposable migration;
- the actual draft function bodies are executed in the isolated PostgreSQL workflow;
- all positive and negative tests above pass;
- transactional rollback and concurrency tests pass;
- the actual API exposure configuration is checked;
- a reviewer verifies the resulting SQL and workflow diffs.

A synthetic role fixture, static regex guardrail, or unrelated full-app RLS pass does not satisfy this gate.

## Current disposition

The existing write-function SQL remains an unapproved draft. The current full-app workflow intentionally does not load it. No live database, Supabase project, paid service, customer data, merge, or deployment is involved or authorized by this plan.
