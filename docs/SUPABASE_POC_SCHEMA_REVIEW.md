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
- Enquiry visibility is scoped by Founder, team membership and assignment.
- Operations Admin is team-scoped; Enquiry Agent is assignment-scoped.
- Auditor is read-only in this draft.
- Audit events have no client write policy.
- Trusted write functions/API are a separate future task and must validate status transitions, assignment, version conflicts and audit writes atomically.

## Important gaps before any use

1. **Not executed:** SQL has not been run against a database.
2. **Not tested:** No role accounts or negative authorization tests exist yet.
3. **Security review required:** Review SECURITY DEFINER helper functions, grants, function ownership and search_path behavior.
4. **Data minimization:** Auditor currently can read enquiry rows under the draft policy, including message/contact fields. Before granting Auditor access, design a redacted view or narrower access model.
5. **Contact field protection:** Field-level masking/restricted views are not yet implemented.
6. **Workflow writes:** No trusted RPC/API functions exist; all client writes are intentionally blocked.
7. **Public intake:** No anonymous/public enquiry submission policy exists; do not expose the table publicly.
8. **Audit integrity:** Append-only intent is not equivalent to tamper-proof audit. Trusted server-side write path and restricted ownership are required.
9. **MFA and privileged access:** Configure and verify before any real administrative use.
10. **Backup/restore:** Must be tested with synthetic data; Free-tier limitations remain a blocker for production.

## Required validation matrix

Use synthetic accounts only and verify:
- Unauthenticated user cannot read any protected table.
- Agent can read only assigned enquiries in their authorized team.
- Agent cannot read another agent's enquiry or notes.
- Operations Admin cannot read outside their active team.
- Auditor cannot write and receives only approved redacted data after the access model is revised.
- User cannot alter profile role, team membership or audit events.
- Disabled profile loses access immediately.
- Cross-team reads and writes are denied.
- Stale version updates are rejected by future trusted write API.
- Invalid status transitions are rejected by future trusted write API.

## Next step

Do a static SQL review and prepare trusted workflow RPC/API specifications and synthetic test cases. Do not create a Supabase project or run this SQL until the Founder separately confirms cloud provisioning. Do not connect the current browser preview to this draft schema.
