# Enquiry Management Requirements

**Status:** Founder-review planning document only.
**Implementation status:** The current enquiry module is a browser-only demonstration using fictional records and browser-local storage. This document does not implement or authorize a backend, database, authentication, API, hosting service, or paid vendor.
**Budget boundary:** Continue documentation and prototype work at ₹0. No paid service or subscription is approved.

## 1. Purpose and scope
Define a safe, auditable future enquiry workflow for SMARTEJ TECHNOLOGIES. The first production vertical slice should allow an authorized team member to receive, review, assign, update and close an enquiry while enforcing access on the server.
In scope: enquiry intake, minimal contact details, status, ownership/assignment, internal notes, search/filter, pagination, audit events, privacy controls and operational reporting.
Out of scope for this phase: marketing automation, bulk messaging, payment collection, AI-based lead scoring, external CRM synchronization and unrestricted exports. These require separate approval and privacy/cost review.

## 2. Current demo versus future system
| Area | Current preview | Future production requirement |
|---|---|---|
| Records | Fictional sample data | Validated server-side records |
| Persistence | Browser localStorage | Managed database with backups |
| Identity | No real login | Managed authentication and secure sessions |
| Permissions | Illustrative labels only | Server-side role and record-scope checks |
| Assignment | Demo interaction | Authorized, concurrency-safe assignment |
| Audit | Browser-local demo list | Server-side append-only audit events |
| Reports | Sample counts | Authorized aggregates from persisted data |
Never enter real customer data, credentials or sensitive information in the current preview.

## 3. Actors and user stories
- **Enquiry submitter:** can submit a minimal enquiry and receive a non-sensitive acknowledgement/reference.
- **Enquiry agent:** can view only enquiries within an explicitly assigned scope, update permitted fields, add internal notes and request reassignment.
- **Team lead:** can view and assign enquiries within their team scope, resolve escalations and review team workload.
- **Administrator:** can manage approved access configuration; elevated access must be limited, justified and audited.
- **Auditor:** can review authorized audit events without editing enquiry content.
- **System operator:** maintains service availability and backups; operational access to customer content must be restricted and logged.

User stories:
1. As a submitter, I can send an enquiry with only the information needed for a response.
2. As an agent, I can see my assigned open enquiries and update their status.
3. As a team lead, I can assign or reassign an enquiry within my authorized team.
4. As an authorized user, I can search and filter records without seeing records outside my scope.
5. As an auditor, I can inspect who changed a record and when, without altering the audit history.

## 4. Proposed data fields
Final fields, lawful purpose, retention and notices require Founder review and privacy/legal review before production.
| Field | Required? | Purpose / validation | Sensitivity |
|---|---|---|---|
| Enquiry ID | System-generated | Opaque unique identifier; never expose sequential database IDs | Internal |
| Name | Optional unless operationally necessary | Trim; length limit; plain text | Personal data |
| Contact method | Required only if a response is requested | Validate selected method | Personal data |
| Contact value | Conditional | Validate format; restrict display; encrypt/protect at rest | Personal data |
| Subject/category | Required | Allowlisted values where practical | General |
| Message | Required | Length limit; plain text; reject executable markup | May contain personal data |
| Status | System-managed | Allowlisted workflow state | Internal |
| Assigned team/user | Optional initially | Must reference active authorized user/team | Internal |
| Created/updated timestamps | System-generated | Server clock in UTC | Internal |
| Internal note | Optional | Role-restricted; length limit; never shown to submitter | Potentially sensitive |
| Resolution reason | Required when closing | Allowlisted category plus concise note if needed | Internal |
| Consent/notice version | Conditional | Store only where needed to evidence the notice/choice | Compliance record |
Do not collect Aadhaar, payment credentials, passwords, precise location, health details or other sensitive data for ordinary enquiries. If a user submits such information unsolicited, restrict access and follow an approved deletion/escalation procedure.

## 5. Workflow and state transitions
Proposed states: New (received, not yet triaged); Open (accepted for handling); In progress (actively being handled); Waiting for submitter (clarification requested); Resolved (answer/action provided); Closed (completed); Reopened (returned to active handling under an approved rule).
Allowed transitions: New → Open; Open → In progress / Waiting for submitter / Resolved; In progress → Waiting for submitter / Resolved; Waiting for submitter → In progress / Resolved; Resolved → Closed / Reopened; Closed → Reopened only by an authorized lead/admin with a reason.
Every transition must validate the current state on the server, record actor/time/reason, and reject unsupported transitions. UI hiding alone is not authorization.

## 6. Assignment and record-level access
- New enquiries enter an unassigned triage queue visible only to the designated intake role/team.
- Agents can access records assigned to them, plus explicitly granted team records.
- Team leads can assign only within their team scope.
- Administrators receive no automatic unrestricted access to message content unless the approved permission policy requires it.
- Reassignment requires an authorized actor and records previous owner, new owner, timestamp and reason.
- Deactivated users cannot receive new assignments; existing records must be reassigned through a controlled process.
- Every list, detail, update, export and attachment request must enforce record scope on the server.
- Default deny: unknown roles, missing scope, expired sessions and malformed permission claims must not grant access.

## 7. API behavior (illustrative only)
No endpoints currently exist. Proposed route families:
- POST /api/v1/enquiries — submit a new enquiry with rate limiting and validation.
- GET /api/v1/enquiries — list only records within caller scope; support bounded pagination and allowlisted filters.
- GET /api/v1/enquiries/{id} — return an authorized record.
- PATCH /api/v1/enquiries/{id} — update permitted fields using a version/ETag to prevent silent overwrites.
- POST /api/v1/enquiries/{id}/assign — assign/reassign within scope.
- POST /api/v1/enquiries/{id}/transitions — request an allowed state transition.
- POST /api/v1/enquiries/{id}/notes — add a restricted internal note.
Expected behavior:
- Validate all input on the server; reject unknown fields and invalid enum values.
- Use consistent errors: 400 malformed request, 401 unauthenticated, 403 unauthorized, 404 absent or intentionally concealed out-of-scope record, 409 stale/conflicting update, 422 validation failure, 429 rate limit, 5xx unexpected service failure.
- Do not leak whether an out-of-scope record exists.
- Use bounded page sizes, stable sort order and opaque cursors where appropriate.
- Use idempotency protection for retryable create/assignment actions where duplicate effects are possible.
- Never return internal notes or contact values to roles lacking permission.
- Do not place secrets or personal data in URLs, analytics events or application logs.

## 8. Audit events
Record at minimum: enquiry created, viewed where policy requires, assigned/reassigned, status changed, permitted fields edited, note added, resolution/closure, reopening, export requested/completed/denied, access denied, and administrative permission changes.
Each event should include server-generated event ID, actor ID, action, target ID, timestamp, outcome, request/correlation ID and a minimal change summary. Avoid copying full message/contact content into logs. Audit storage must be server-side, access-controlled, tamper-resistant and retained under an approved schedule. The current browser audit preview does not satisfy these requirements.

## 9. Privacy and data minimization
- Publish a clear purpose/notice and contact route before collecting production enquiries.
- Collect only fields needed to respond and operate the service.
- Define retention/deletion periods by enquiry status and legal obligations before launch.
- Restrict contact data and internal notes by role; mask contact values in list views where feasible.
- Protect transport and stored data; manage encryption keys and secrets outside source control.
- Provide a process for access, correction, deletion and grievance requests as legally applicable.
- Review vendors, data location, subprocessors, breach response and backup deletion before selecting a provider.
- Do not use enquiry content for AI training, advertising or unrelated profiling without a separate lawful basis and explicit approval.

## 10. Synthetic test plan
Use generated names, fake contact values and fictional messages only.
Functional tests: create a valid enquiry; reject missing/oversized/malformed input and unknown status; verify trimming and safe rendering; test every allowed and disallowed transition; assign/reassign/deactivate assignee; verify filters and bounded pagination; simulate stale updates; retry idempotent requests without duplicates.
Authorization and privacy tests (release-critical): anonymous access denied; agent cannot access another scope; team lead cannot assign outside team; auditor cannot edit; unauthorized users cannot export or read internal notes/contact values; tampered claims and expired sessions fail closed; out-of-scope lookups conceal existence; logs/errors expose no message bodies, contact values, tokens or secrets.
Reliability tests: rate-limit repeated public submissions; default to no attachments until separately reviewed; test concurrent assignment/status updates; test backup restore, deletion propagation, audit integrity and service recovery; alert on repeated denied access and unusual export activity.

## 11. Acceptance criteria
Production release requires: implemented and tested authentication/session lifecycle; server-side role and record-level authorization on every API; approved managed database with tested backup/restore; input validation/output encoding/rate limits/concurrency controls; protected server-side audit; approved privacy notice/data inventory/retention/deletion/grievance process; monitoring and incident response; passed security and negative authorization tests; and explicit Founder approval of vendors, data location and recurring costs.

## 12. Release blockers and next decisions
Blocked pending Founder review: final roles and team structure; whether name/contact are both necessary; intake channels; response-time expectations; retention schedule; permitted exports; grievance/contact process; hosting/database/authentication vendor; data location; budget and recurring cost ceiling.
**No implementation decision is implied by this document.** The immediate ₹0 work is requirements review, synthetic test design and improving the browser-only preview. Backend coding, vendor selection, paid plans and production data collection require separate explicit approval.