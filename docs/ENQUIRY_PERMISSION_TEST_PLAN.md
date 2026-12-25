# Enquiry Management — Permission Test Plan (DESIGN ONLY)

**Status:** Draft; selected synthetic PostgreSQL 16 integration cases run in GitHub Actions. Supabase/PostgREST API checks remain unexecuted.  
**Scope:** Review companion to `supabase/poc_schema_design.sql`.  
**Data:** Synthetic identities and fictional enquiries only. Never use real customer or employee data.  
**Execution gate:** Do not create a Supabase project, run SQL, connect authentication, or incur cost without separate explicit approval.

## 1. Security assumptions to validate

- Authentication identity comes only from the verified server session (`auth.uid()`); never trust a user ID or role supplied by the browser.
- Profile role and active status are provisioned by a trusted administrative process. A user cannot promote, reactivate, or reassign themselves.
- Team membership is active and checked on every scoped read/write.
- Enquiry agents can access only enquiries assigned to them and belonging to a team they actively belong to.
- Operations admins can access enquiries in their active teams.
- Founder admin can access all records for this single-organization proof of concept.
- Auditor and read-only analyst have no direct access to raw enquiry, note, membership, or audit tables in this draft.
- No client-side INSERT, UPDATE, or DELETE is currently granted. A future trusted write API must be separately reviewed and tested.
- RLS is defense in depth, not a substitute for server-side validation, MFA, monitoring, backups, or independent security review.

## 2. Synthetic test identities

| Alias | Proposed role | Active? | Team membership |
|---|---|---:|---|
| user_founder | founder_admin | Yes | Team Red |
| user_ops_red | operations_admin | Yes | Team Red |
| user_agent_red_1 | enquiry_agent | Yes | Team Red |
| user_agent_red_2 | enquiry_agent | Yes | Team Red |
| user_ops_blue | operations_admin | Yes | Team Blue |
| user_analyst | read_only_analyst | Yes | Team Red |
| user_auditor | auditor | Yes | Team Red |
| user_inactive | enquiry_agent | No | Team Red |
| user_unassigned | enquiry_agent | Yes | No active team |

All aliases must map to disposable synthetic auth identities only. Do not create actual accounts for these aliases unless a separately approved test environment exists.

## 3. Synthetic enquiry fixtures

| Alias | Team | Assigned to | Status |
|---|---|---|---|
| ENQ-RED-1 | Red | user_agent_red_1 | new |
| ENQ-RED-2 | Red | user_agent_red_2 | in_progress |
| ENQ-BLUE-1 | Blue | user_ops_blue | open |
| ENQ-RED-UNASSIGNED | Red | null | waiting_submitter |

Fixtures must contain fictional names and non-routable/example contact values only.

## 4. Read authorization matrix

Legend: **Allow** = expected row visibility; **Deny** = zero rows / access denied.

| Actor | Team Red enquiries | Team Blue enquiries | Internal notes in scope | Raw audit events |
|---|---:|---:|---:|---:|
| user_founder | Allow | Allow | Allow | Allow |
| user_ops_red | Allow | Deny | Allow | Deny |
| user_agent_red_1 | ENQ-RED-1 only | Deny | Notes for ENQ-RED-1 only | Deny |
| user_agent_red_2 | ENQ-RED-2 only | Deny | Notes for ENQ-RED-2 only | Deny |
| user_ops_blue | Deny | Allow | Notes in Team Blue | Deny |
| user_analyst | Deny | Deny | Deny | Deny |
| user_auditor | Deny | Deny | Deny | Deny |
| user_inactive | Deny | Deny | Deny | Deny |
| user_unassigned | Deny | Deny | Deny | Deny |
| unauthenticated / anon | Deny | Deny | Deny | Deny |

The current SQL policy grants founder access to all teams and records. Validate this explicitly; if multi-organization tenancy is later introduced, this policy must be redesigned rather than extended by assumption.

## 5. Negative and abuse-case tests

| ID | Attempt | Expected result |
|---|---|---|
| SEC-01 | Anonymous user selects any exposed table | Denied |
| SEC-02 | Inactive profile selects enquiries | Zero rows / denied |
| SEC-03 | Agent 1 guesses Agent 2's enquiry UUID | Zero rows |
| SEC-04 | Team Red operations admin queries Team Blue | Zero rows |
| SEC-05 | Agent queries unassigned enquiry in own team | Zero rows |
| SEC-06 | Analyst queries raw enquiries, notes, profiles, memberships, or audit | Denied |
| SEC-07 | Auditor queries raw enquiries, notes, profiles, memberships, or audit | Denied |
| SEC-08 | Agent attempts helper function through public API/RPC | Denied because private schema must not be API-exposed; RLS can still invoke approved helpers |
| SEC-09 | User attempts to update own profile role or active flag | Denied (no client write grant) |
| SEC-10 | User attempts to add self to another team | Denied (no client write grant) |
| SEC-11 | User attempts direct insert/update/delete on enquiries | Denied (no client write grant) |
| SEC-12 | User attempts to insert/update/delete audit events | Denied |
| SEC-13 | User supplies another actor's ID in request payload | Must be ignored/rejected by future server API; actor derived from authenticated session |
| SEC-14 | User submits a fake team ID or assignee outside their scope | Must be rejected by future trusted write API |
| SEC-15 | Concurrent updates use the same version number | One succeeds; stale update rejected by future optimistic-lock API |
| SEC-16 | Status transition skips allowed workflow or resolves without reason | Rejected by future trusted write API |
| SEC-17 | SQL objects are shadowed through a malicious search_path | No effect; security-definer functions must retain pinned empty search_path and schema-qualified references |
| SEC-18 | Client tries to call trigger function as RPC | Denied |
| SEC-19 | Client submits oversized subject/message/note or invalid contact pair | Database constraints reject |
| SEC-20 | Client tries to forge updated_at | Trigger must overwrite it on updates |
| SEC-21 | User attempts to delete an enquiry referenced by notes/audit | Restricted by foreign keys; retention policy must be decided separately |
| SEC-22 | User tries to access a team after membership is deactivated | Access removed on next query |
| SEC-23 | Founder role is deactivated | Founder access removed on next query |
| SEC-24 | User tries to create an audit event with another actor identity | Denied; future audit writer must set actor from verified session |
| SEC-25 | Authenticated client calls private helper through public API/RPC | Denied; private schema must be excluded from PostgREST exposed schemas |
| SEC-26 | Client attempts to call is_team_member with guessed team UUIDs through API | Denied; no helper RPC surface |
| SEC-27 | Client attempts to call can_access_enquiry with guessed identifiers through API | Denied; no helper RPC surface |
| SEC-28 | Reviewer inspects SECURITY DEFINER owners and effective privileges | Only approved least-privilege ownership and grants are accepted |
| SEC-29 | Reviewer inspects exposed API schemas and database default privileges | Private helper schema is not API-exposed; no unintended inherited grants |

## 6. SQL review checklist before any execution

- [ ] Review all table owners, schema usage, default privileges, and grants.
- [ ] Confirm helper functions cannot be abused as data-exfiltration RPCs.
- [ ] Confirm SECURITY DEFINER function owner is a dedicated least-privilege no-login role.
- [ ] Confirm function EXECUTE grants and RLS policies behave as intended on the chosen PostgreSQL/Supabase version.
- [ ] Check policy recursion and query plans with representative synthetic data.
- [ ] Confirm no unintended privileges are inherited through PUBLIC, anon, authenticated, or default grants.
- [ ] Verify all tables exposed through the API have RLS enabled and appropriate grants.
- [ ] Verify public intake is handled only by a trusted server-side endpoint and cannot choose arbitrary team IDs.
- [ ] Review PII minimization, retention, deletion, export, and incident-response requirements.
- [ ] Obtain independent security review before any real data or production use.

## 7. Important implementation gaps

This plan does **not** claim the current schema is safe or tested. The schema remains a draft. CI executes it in a disposable PostgreSQL 16 service with fictional fixtures; this is not a deployed or Supabase-connected database. In particular:

1. No trusted write RPC/API exists yet for creating enquiries, assigning owners, adding notes, changing status, or recording audit events.
2. No redacted team-scoped reporting projection exists for analysts or auditors.
3. No public intake endpoint, rate limiting, spam protection, or abuse monitoring exists.
4. Selected automated RLS integration tests run in isolated PostgreSQL 16 CI; not all 29 negative cases or Supabase/PostgREST API cases are covered.
5. No MFA, backup/restore test, retention policy, or production monitoring has been configured.

**Release gate:** Keep the admin preview non-production and use synthetic data only until schema review, automated permission tests, manual mobile/desktop testing, and an explicit deployment approval are complete.


## 8. Verified CI coverage (2026-12-22)

GitHub Actions run #361 completed successfully against commit `d1fb468820e7814ae22a395765f4ce3e9ac17067`. The workflow output confirms:

- SQL schema execution and privilege smoke checks passed in an isolated PostgreSQL 16 service.
- Selected RLS integration checks passed for founder, operations, agents, analyst, auditor, inactive, and unassigned synthetic identities.
- Tested visibility boundaries include founder-wide access, team-scoped operations access, agent assignment scoping, and denial for analyst/auditor/inactive/unassigned users.
- Direct client write privileges tested by the script remain denied.

This does not mean every SEC-01–SEC-29 case has been automated. In particular, SEC-25–SEC-27 require a real disposable PostgREST/Supabase API surface; SEC-28–SEC-29 require environment-specific ownership, effective-grant, default-privilege, and exposed-schema inspection. These remain unchecked until such an environment is separately approved and provisioned.
