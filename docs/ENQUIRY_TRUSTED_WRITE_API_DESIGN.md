# Enquiry Trusted Write API — Design Specification

**Status:** Design only. No write RPC/function is implemented or deployed.
**Database:** Companion to `supabase/poc_schema_design.sql`.
**Test data:** Synthetic identities and fictional enquiries only.
**Release gate:** Do not grant client write access or connect the browser admin preview until the API has independent review and disposable Supabase/PostgREST integration tests.

## 1. Security boundary

The browser must never write directly to `enquiries`, `enquiry_notes`, `profiles`, `team_members`, or `audit_events`. Client roles currently have SELECT-only access. All mutations must pass through a small allowlisted server-side API surface.

For Supabase, prefer narrowly scoped RPC functions in an explicitly exposed API schema (or a trusted Edge Function). Keep policy helpers in the non-exposed `private` schema. Do not expose generic table-write endpoints or SECURITY DEFINER helpers.

Every mutation must derive the actor from the verified request session (`auth.uid()`). Never accept `actor_user_id`, role, active status, or authoritative team membership from request JSON.

## 2. Proposed operations and authorization

| Operation | Allowed actor | Required checks |
|---|---|---|
| Create public enquiry | Anonymous/public intake handler only, after anti-abuse controls exist | Server chooses intake team; strict field validation; rate limit; no caller-selected team, assignee, status, or audit actor |
| Assign / reassign enquiry | Founder; operations admin in an active team | Target enquiry in actor scope; target assignee active and member of same team; expected version matches |
| Add internal note | Founder; in-scope operations admin; agent assigned to that enquiry | Actor active; enquiry visible to actor; note length 1–3000; author derived from session |
| Change status | Founder; in-scope operations admin; assigned agent within allowed transition set | Actor active and scoped; valid transition; resolution reason required; expected version matches |
| Reopen resolved enquiry | Founder or in-scope operations admin only | Explicit reason; expected version; append audit event |
| Profile/role/team membership changes | Trusted out-of-band administrative process only | Never available to ordinary client RPC |

No public intake endpoint is approved by this document. It remains disabled until spam prevention, privacy notice/consent, data retention, rate limits, and operational ownership are designed.

## 3. Proposed status transition rules

Stored statuses are `new`, `open`, `in_progress`, `waiting_submitter`, and `resolved`.

| From | To | Proposed authority | Conditions |
|---|---|---|---|
| new | open | Founder / in-scope operations / assigned agent | Valid assignment/scope |
| open | in_progress | Founder / in-scope operations / assigned agent | Valid assignment/scope |
| in_progress | waiting_submitter | Founder / in-scope operations / assigned agent | Optional internal note |
| waiting_submitter | in_progress | Founder / in-scope operations / assigned agent | Response received / documented |
| in_progress | resolved | Founder / in-scope operations / assigned agent | Non-empty resolution reason |
| resolved | open | Founder / in-scope operations only | Non-empty reopen reason |
| any other transition | — | Deny | No implicit or client-defined transitions |

These are proposed product rules, not yet approved business policy. The implementation must centralize them in one server-side transition validator and test every allowed and denied edge.

## 4. Required request contracts

All requests must validate input types, lengths, UUID syntax, and reject unknown fields. Example payloads are illustrative only.

### Assign enquiry
```json
{
  "enquiry_id": "uuid",
  "assignee_user_id": "uuid",
  "expected_version": 3
}
```

### Add internal note
```json
{
  "enquiry_id": "uuid",
  "note": "Internal note text"
}
```

### Change status
```json
{
  "enquiry_id": "uuid",
  "new_status": "resolved",
  "resolution_reason": "Issue addressed",
  "expected_version": 4
}
```

Do not accept a client-supplied team ID, actor ID, role, created timestamp, updated timestamp, or audit metadata as authoritative input.

## 5. Transaction requirements

Each mutation must execute atomically in one database transaction:

1. Resolve actor from the verified session.
2. Confirm active profile and role.
3. Lock the target enquiry row (`SELECT ... FOR UPDATE`) and verify actor scope.
4. Compare `expected_version`; reject stale writes without modifying data.
5. Validate operation-specific rules and target assignee membership.
6. Apply only the permitted column changes; increment `version` exactly once.
7. Insert the audit event using the session-derived actor and server-generated event metadata.
8. Commit; on any failure, roll back both the business change and audit insert.

Use a stable machine-readable error contract (unauthenticated, forbidden, not_found_or_out_of_scope, invalid_transition, validation_error, stale_version). Avoid revealing whether an out-of-scope UUID exists.

## 6. Audit event requirements

Audit events must be written only by the trusted mutation path. Client roles must never insert, update, or delete audit rows. Each event should record:
- Session-derived actor ID
- Operation/event type
- Entity type and ID
- Server timestamp
- Minimal before/after values needed for accountability (never secrets or unnecessary personal data)
- Request correlation ID generated or validated by the trusted server

Audit data should be append-only for client-facing roles. Strong tamper resistance still requires database ownership/grants and operational controls; a table alone is not immutable.

## 7. Mandatory automated test matrix before implementation approval

- Anonymous caller cannot invoke staff mutation operations.
- Authenticated user with no active profile cannot mutate.
- Analyst and auditor cannot mutate.
- Agent cannot assign/reassign any enquiry.
- Agent cannot add notes or change status on another agent's enquiry.
- Agent cannot mutate an enquiry outside active team membership.
- Operations admin cannot mutate another team's enquiry.
- Operations admin cannot assign to an inactive or out-of-team user.
- Founder can perform approved operations only.
- Caller-supplied actor ID, role, team ID, timestamps, and audit actor are rejected or ignored.
- Invalid status transitions are rejected.
- Resolving without a reason is rejected.
- Reopening by an agent is rejected; reopening without a reason is rejected.
- Stale `expected_version` is rejected and leaves data unchanged.
- Two concurrent updates using the same version cannot both succeed.
- Failed business mutation creates no audit row.
- Successful mutation creates exactly one matching audit row in the same transaction.
- Direct table writes remain denied.
- Private helper functions remain unavailable through PostgREST RPC.
- Request-size limits, SQL injection resistance, and rate limits are tested at the API boundary.

## 8. Implementation sequence

1. Approve the role/transition matrix as business policy.
2. Review function ownership, grants, API schema exposure, and Supabase security architecture.
3. Implement one operation at a time in a separate migration/branch; do not weaken direct table grants.
4. Add SQL tests for success, denial, rollback, stale version, and concurrency.
5. Add disposable Supabase/PostgREST integration tests with synthetic accounts.
6. Obtain independent security review.
7. Only then consider connecting the admin UI, with explicit approval.

## Current decision

**No trusted write API is implemented yet.** This specification closes the design gap only; it does not authorize provisioning, production data, public intake, deployment, or spending.
