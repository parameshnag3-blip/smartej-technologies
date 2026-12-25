# SECURITY DEFINER Effective-Privilege Review

**Status:** Source-level review only; not a production security approval.  
**Reviewed branch:** `feature/admin-dashboard-consolidated-preview`  
**Scope:** `supabase/poc_schema_design.sql`, `supabase/enquiry_write_functions_draft.sql`, `docs/POSTGREST_API_EXPOSURE_CHECKLIST.md`, and `scripts/test-security-definer-owner.sql`.

## Findings

### 1. Dedicated function owner is not yet established — BLOCKER

The SQL design says the migration must be executed by a dedicated least-privilege NOLOGIN owner, but it does not create or assign that owner. The owner-verification script checks functions already owned by `smartej_security_owner`; it does not prove that the migration process actually used that role, nor that the role has only the exact table privileges needed by each helper.

**Required before any migration:** decide and document the owner model; provision it only in a disposable environment first; explicitly assign every SECURITY DEFINER function to the reviewed owner; inspect effective privileges and ownership after migration. Do not infer safety from the role name or NOLOGIN attribute.

### 2. RLS behavior inside SECURITY DEFINER helpers needs a dedicated test — BLOCKER

The helper functions query `public.profiles` and `public.team_members`. The profiles RLS policy itself calls `private.is_active_admin()`, which queries `public.profiles`. If the SECURITY DEFINER owner is neither the table owner nor a role with an intentionally approved RLS-bypass model, the helper's queries remain subject to RLS and can recurse through the policy. The current owner-check script explicitly rejects `BYPASSRLS`, so it does not resolve this design question.

**Required before approval:** reproduce the actual policies and helpers in an isolated PostgreSQL 16 fixture. Test all intended identities, including unauthenticated, inactive, founder, operations, agent, analyst and auditor. Verify there is no infinite-recursion error, unintended row visibility, or authorization bypass. Choose a narrowly controlled and reviewed design; do not simply grant `BYPASSRLS` to make the test pass.

### 3. EXECUTE is granted to authenticated on private helpers — CONDITIONAL / API GATE

Both SQL drafts revoke default function execution and then grant EXECUTE on policy helpers (and draft write functions) to `authenticated`. This can be necessary for policy evaluation, but it is not by itself proof that the functions are unreachable as RPC endpoints.

**Required before any API connection:** keep `private` out of the PostgREST exposed-schema allowlist and verify the live configuration plus negative anonymous/authenticated RPC requests against a disposable Supabase/PostgREST environment. PostgreSQL-only CI cannot verify API routing or exposed-schema configuration.

### 4. Current owner test is narrower than a complete effective-privilege audit — GAP

The current script checks function owners, selected role attributes, membership involving the owner, relation ownership, and client CREATE on `private`. It does not fully enumerate inherited/effective privileges, ACLs on every referenced relation and sequence, function EXECUTE paths, default privileges for every object-creating role, or PostgREST configuration.

**Required before approval:** capture effective privileges for the function owner and client roles on every referenced object; review role membership/inheritance and default ACLs; verify schema ownership and grants; retain redacted evidence.

### 5. Public trigger function permissions and migration ownership need review — GAP

The trigger function `public.set_enquiry_updated_at()` has client EXECUTE revoked, but its owner, trigger execution behavior, and migration role ownership should be included in the same disposable-environment review. Confirm the trigger cannot be invoked through an exposed RPC path and that its table update behavior is constrained to the trigger use case.

## Current evidence

- The dedicated owner-verification workflow completed successfully against an isolated synthetic PostgreSQL 16 fixture.
- That fixture contains one simple SECURITY DEFINER function and synthetic roles. It does **not** reproduce the complete SMARTEJ schema, RLS policies, write functions, Supabase Auth, or PostgREST.
- The PostgREST checklist remains unexecuted against a live/disposable API.
- No production database, Supabase project, customer data, paid service, merge, or deployment was used.

## Release decision

**NOT APPROVED for production migration or API connection.** Resolve findings 1–5, add full-schema PostgreSQL 16 tests, execute negative authorization and recursion tests, verify PostgREST schema exposure, and obtain a separate explicit approval before provisioning or deployment.


## Follow-up synthetic candidate evidence (2026-12-24)

A separate authorization-projection candidate fixture was added in `scripts/test-rls-projection-candidate.sql`. For commit `9d75b6ea53a019e54e0104e2df0fbb591bd048d5`, the following isolated CI jobs completed successfully:

- RLS projection candidate test: run `51628984443` — success.
- SECURITY DEFINER owner verification: run `51628991467` — success.
- Static site checks: run `51628991418` — success.
- PostgREST API exposure negative test: run `51628991516` — success.
- Additional RLS projection candidate test: run `51628991598` — success.

The candidate fixture uses a dedicated `NOLOGIN`, non-`BYPASSRLS` helper owner with SELECT-only access to minimal private authorization projection tables. It checks sample founder, operations, assigned-agent, and inactive-user visibility boundaries, plus direct client projection/source-write denials. This is useful synthetic evidence for a proposed pattern only. It does not implement or verify trusted source-to-projection synchronization, the full application schema and write RPCs, all analyst/auditor/unauthenticated cases, production migration ownership, effective privileges across every object, or an actual Supabase/PostgREST environment.

The disposable PostgREST negative test passed for the fixture only; actual target exposed-schema configuration remains unverified. Findings 1–5 and the production release decision below therefore remain unchanged.
