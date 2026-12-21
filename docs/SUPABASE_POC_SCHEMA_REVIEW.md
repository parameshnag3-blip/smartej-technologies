# Supabase PoC Schema and RLS Review

**Status:** Draft design prepared; not executed or security-tested.  
**Budget:** ₹0 only.  
**Scope:** Synthetic-data development PoC; no production data.

## Files

- `supabase/poc_schema_design.sql` — draft PostgreSQL schema, helper functions, RLS enablement and restrictive read policies.

## Proposed tables

| Table | Purpose | Client write access |
|---|---|---|
| profiles | Auth user to approved role mapping | None |
| teams | Operational teams | None |
| team_members | Team membership | None |
| enquiries | Enquiry intake and workflow | None yet |
| enquiry_notes | Private staff notes | None yet |
| audit_events | Event history | None |

## Deliberate security choices

- RLS enabled on every listed table.
- Client privileges revoked first; only narrow SELECT grants restored.
- No client role can create or change its own role.
- No browser-side insert/update/delete path is provided yet.
- Enquiry visibility is scoped by active Founder, team membership and assignment; every enquiry must belong to a team.
- Operations Admin is team-scoped; Enquiry Agent is assignment-scoped.
- Auditor and read-only analyst are denied direct table access until a separate team-scoped redacted projection is designed and tested.
- Audit events have no client write policy.
- Trusted write functions/API are a separate future task and must validate status transitions, assignment, version conflicts and audit writes atomically.

## Important gaps before any use

1. **Not executed:** SQL has not been run against a database.
2. **Not tested:** No role accounts or negative authorization tests exist yet.
3. **Security review required:** Explicit EXECUTE grants now restrict helper invocation to authenticated users, but review SECURITY DEFINER owner privileges, schema/table grants and search_path behavior in a disposable project.
4. **Auditor and analyst access:** Direct access has been removed from the revised draft. They remain denied until a separately reviewed, team-scoped redacted projection with an explicit field allowlist exists.
5. **Contact field protection:** No redacted reporting projection exists; raw enquiry and note access must remain unavailable to Auditor/Analyst.
6. **Workflow writes:** No trusted RPC/API functions exist; all client writes are intentionally blocked.
7. **Public intake:** No anonymous/public enquiry submission policy exists; do not expose the table publicly.
8. **Audit integrity:** Append-only intent is not equivalent to tamper-proof audit. Trusted server-side write path and restricted ownership are required.
9. **MFA and privileged access:** Configure and verify before any real administrative use.
10. **Workflow semantics:** The revised status enum excludes `closed` and `reopened`; reopening is a privileged action that returns a resolved record to `open`. `team_id` is now mandatory and public intake must assign the designated intake team server-side. An update trigger maintains `updated_at`.
11. **Backup/restore:** Must be tested with synthetic data; Free-tier limitations remain a blocker for production.

## Required validation matrix

Use synthetic accounts only and verify:
- Unauthenticated user cannot read any protected table.
- Agent can read only assigned enquiries in their authorized team.
- Agent cannot read another agent's enquiry or notes.
- Operations Admin cannot read outside their active team.
- Auditor and Analyst have no direct access to raw enquiries, notes, memberships or audit events; a future redacted projection must be tested before granting any reporting access.
- User cannot alter profile role, team membership or audit events.
- Disabled profile loses access immediately.
- Cross-team reads and writes are denied.
- Stale version updates are rejected by future trusted write API.
- Invalid status transitions are rejected by future trusted write API.

## Revised static hardening (2026-12-21)

The draft SQL now removes Auditor from raw enquiry/note access, limits direct audit-event reads to active Founder accounts, denies Auditor/Analyst direct table access, requires active profiles for profile/membership reads, adds explicit helper-function EXECUTE grants, requires a non-null team on every enquiry, adds an `updated_at` trigger, and removes `closed`/`reopened` from the status enum. These are source-level changes only; no SQL has been executed or tested. The migration owner and SECURITY DEFINER privileges still require expert review.

## Next step

Prepare a dedicated redacted reporting projection and trusted workflow RPC/API implementation plan; then run a source-level policy consistency review and synthetic test design. Do not create a Supabase project or run this SQL until the Founder separately confirms cloud provisioning. Do not connect the current browser preview to this draft schema.
