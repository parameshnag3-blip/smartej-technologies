# Secure Enquiry Workflow API/RPC Design (Draft)

**Status:** Documentation-only design. Not implemented, executed, or security-tested.  
**Provider:** Supabase Free remains provisional. No cloud project or database has been created.

## 1. Security invariants
- Derive identity only from the verified server-side session/JWT; never trust client-supplied user ID, role, team ID, or actor name.
- Check account active status, role permission, and team ownership on every operation.
- Clients receive no direct INSERT/UPDATE/DELETE privileges on protected workflow tables. Writes go through trusted server-side handlers or narrowly scoped database functions.
- Update the enquiry and insert its audit event in the same transaction. If either write fails, both roll back.
- Do not return contact details or message content to roles that do not need them. Auditor access must use a redacted projection.
- Bound and validate all inputs; errors must not disclose whether another team's record exists.

## 2. Proposed operations
| Operation | Allowed roles | Required checks |
|---|---|---|
| createEnquiry | Public intake handler; authorized staff | Rate limit; validate; assign team server-side; create initial status and audit event atomically |
| assignEnquiry | Founder, Operations Admin | Active actor; authorized team; target assignee active and team member; expected version matches |
| changeEnquiryStatus | Founder, Operations Admin, assigned Enquiry Agent | Allowed transition; team and assignment checks; expected version matches |
| addEnquiryNote | Founder, Operations Admin, assigned Enquiry Agent | Team/assignment checks; note length limit; visibility classification |
| readEnquiry | Roles with record access | Team scope; field-level projection; no cross-team leakage |
| listAuditEvents | Founder only in the current draft | Active Founder session; no client writes; metadata allowlist and server-side audit insertion |

Auditor and read_only_analyst remain denied direct table access. A separate team-scoped redacted reporting projection is a future design item and must not be enabled until its field allowlist and negative tests are approved.

Public intake must use a server-side endpoint with abuse controls. Do not grant anonymous table writes.

## 3. Initial status transition policy (proposed; Founder approval required)
Stored statuses are exactly: `new`, `open`, `in_progress`, `waiting_submitter`, and `resolved`. There is no stored `reopened` or `closed` status.
- New -> Open: Founder, Operations Admin, or trusted intake handler.
- Open -> In Progress: Founder, Operations Admin, assigned Enquiry Agent.
- In Progress -> Waiting: Founder, Operations Admin, assigned Enquiry Agent.
- Waiting -> In Progress: Founder, Operations Admin, assigned Enquiry Agent.
- Open/In Progress/Waiting -> Resolved: Founder, Operations Admin, assigned Enquiry Agent; a resolution reason is mandatory.
- Resolved -> Open: Founder or Operations Admin only, with a mandatory reopening reason. Record a `reopened` audit event; the stored status becomes `open`.
- Any transition not listed above is rejected. A future `closed`/archive state requires separate retention-policy approval.

Every enquiry must have a non-null team. Public intake assigns a designated intake team server-side; clients cannot choose or omit the team.

## 4. Transaction and concurrency contract
Each write request includes record ID (except create), action and bounded payload, expected integer version, and client-generated idempotency key.

Trusted handler flow:
1. Authenticate and derive actor ID from the session.
2. Load active profile, role, team membership, and target record within authorized scope.
3. Validate transition, assignment, required reason, payload length, and allowed fields.
4. Begin transaction; lock target row or conditionally update only where version equals expected_version.
5. Apply update and increment version.
6. Insert audit event with actor, action, timestamp, record ID, old/new status, and safe metadata.
7. Store idempotency result and commit.
8. Return the minimal permitted response.

A version mismatch returns conflict and requires refresh. Repeated idempotency keys return the original result without duplicate notes, transitions, or audit events. Enforce rate limits at the trusted API boundary and protect idempotency records with a database uniqueness constraint.

## 5. Audit event requirements
- Audit events are append-only for application roles.
- Include actor, action, record, timestamp, request/idempotency identifier, and status/version change.
- Never store passwords, tokens, full payment details, or unnecessary contact/message data in audit metadata.
- A database table alone is not tamper-proof: privileged database owners can still alter it. Production integrity requires restricted credentials, backups, monitoring, and operational controls.

## 6. Error contract
- 401: no valid session.
- 403: authenticated but not permitted; use generic responses where record existence could leak.
- 404: record not found within authorized scope.
- 409: version conflict or idempotency-key payload mismatch.
- 422: invalid field, transition, or missing required reason.
- 429: rate limit exceeded.
- 500: generic failure with correlation ID; sensitive internals stay in server logs.

## 7. Implementation gates
Before SQL/API execution: approve role matrix, contact-field access, retention policy, public intake requirements, and operational owner; approve provider and provisioning separately. The current SQL draft keeps Auditor/Analyst denied direct access until a team-scoped redacted reporting projection is separately reviewed. Then implement server-side functions, redacted views, MFA policy, backups/recovery, and negative security tests. No production data until all gates pass.
