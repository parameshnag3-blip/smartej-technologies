# SMARTEJ TECHNOLOGIES — Admin Dashboard Phase 1 Requirements Freeze

**Status:** Phase 1 planning package prepared for Founder review  
**Date:** 21 December 2026  
**Budget:** ₹0. This document authorizes no purchase, subscription, account creation, deployment or data collection.  
**Implementation boundary:** The current Admin Dashboard is a static preview using fictional sample data and browser-local storage. It is not a secure admin system.

## 1. Objective

Define the scope, users, workflows, information needs, boundaries and acceptance criteria for a future SMARTEJ TECHNOLOGIES admin system before researching providers or building a backend.

The first operational workflow to validate is Enquiry Management. The other dashboard modules remain part of the planned admin console, but must not delay a narrow, secure first release.

## 2. Product scope and priority

### First priority — Enquiry Management
- Receive and triage a prospective customer's enquiry.
- Assign an enquiry to an authorized team member.
- Track status, follow-up, resolution and closure.
- Add internal notes that are never exposed to the submitter.
- Search and filter only records the signed-in user is authorized to see.
- Preserve a traceable history of assignment and status changes.
- Minimize contact information and retain it only under an approved policy.

### Admin console modules planned
1. Overview and dashboard search.
2. Enquiry management.
3. Product catalogue and release-state management.
4. Support tickets and assignment.
5. Content drafts, review and publishing workflow.
6. Team roster and role administration.
7. Audit history and security events.
8. Aggregate reports and controlled exports.

### Out of scope for the first production slice
- Payments, refunds or financial account access.
- Bulk marketing, automated messaging or CRM integrations.
- AI lead scoring or AI training on enquiry content.
- File attachments.
- Unrestricted record exports.
- Public user registration or self-service admin role assignment.
- Any feature that requires an unapproved paid service.

## 3. Actors and intended access

| Actor | Intended responsibility | Initial access boundary |
|---|---|---|
| Founder / Super Admin | Owns policy and approves privileged access | Full admin control only with strong authentication and audit |
| Operations Admin / Team Lead | Triage, team assignment and operational oversight | Enquiries and support within approved team scope |
| Enquiry Agent | Responds to assigned enquiries | Assigned records and permitted fields only |
| Product Manager | Maintains product catalogue | Product module only |
| Content Manager | Drafts and edits content | Content drafts; publication requires separate approval |
| Support Agent | Handles assigned support tickets | Assigned tickets and necessary message fields only |
| Read-only Analyst | Reviews business trends | Approved non-identifying aggregate reports only |
| Auditor | Reviews security and business audit events | Read-only audit scope; cannot alter events |

All access is deny-by-default. Role labels in the current browser preview are illustrative only. Real permissions must be checked by a trusted backend for every request and record.

## 4. Enquiry user journeys

1. **Intake:** A submitter provides a subject/category, message and only the contact method/value needed for a response. A server creates an opaque reference and places the record in a restricted triage queue.
2. **Triage:** An authorized intake user reviews the enquiry, validates its category and assigns it to an active team/user within their scope.
3. **Handling:** The assigned agent reviews permitted fields, adds internal notes, updates status and records a follow-up outcome.
4. **Waiting:** If clarification is needed, the agent marks the enquiry as waiting for the submitter. The internal note remains private.
5. **Resolution:** The agent records a concise resolution reason and marks the enquiry resolved.
6. **Closure / reopen:** An authorized user closes a resolved enquiry. Reopening requires an authorized actor and reason.
7. **Audit:** Assignment, status, access-denial and sensitive administrative actions are recorded by trusted server-side code.

## 5. Proposed enquiry information inventory

| Field | Requirement | Handling |
|---|---|---|
| Opaque enquiry ID/reference | Required | Generated server-side; never expose sequential database IDs |
| Name | Optional | Collect only if needed to respond |
| Contact method and value | Conditional | Required only when a response is requested; restrict and mask display |
| Category/subject | Required | Allowlisted category where practical; bounded plain text |
| Message | Required | Plain text, length-limited, safely rendered |
| Status | Required | Server-controlled allowlisted state |
| Team/assignee | Optional at intake | Must reference an active authorized team/user |
| Internal note | Optional | Private to permitted staff; never submitter-visible |
| Resolution reason | Required on closure | Allowlisted reason plus minimal note |
| Created/updated timestamps and version | Required | Server-generated UTC values; version protects against stale updates |
| Notice/consent version | Conditional | Store only when needed to evidence the notice or choice |

Do not request Aadhaar, passwords, payment credentials, health information, precise location or other sensitive information for an ordinary enquiry. Do not import real records into the prototype.

## 6. Enquiry workflow states

Proposed states:
- New
- Open
- In progress
- Waiting for submitter
- Resolved
- Closed
- Reopened

Allowed transitions:
- New → Open
- Open → In progress / Waiting for submitter / Resolved
- In progress → Waiting for submitter / Resolved
- Waiting for submitter → In progress / Resolved
- Resolved → Closed / Reopened
- Closed → Reopened only with authorized role and reason

The backend must validate the current state and actor permission on every transition. Client-side buttons or hidden controls are never the security boundary.

## 7. Functional acceptance criteria

The first Enquiry Management slice is ready for technical design only when:
- Required and optional fields, validation and maximum lengths are approved.
- Each actor's read, create, update, assign, note, close and export permissions are explicit.
- An agent cannot access another agent's out-of-scope record.
- Team leads cannot assign outside their team.
- Internal notes and restricted contact values are not exposed to unauthorized roles.
- All allowed and disallowed state transitions are enumerated.
- Concurrent updates cannot silently overwrite newer changes.
- Lists use bounded pagination and authorized filters.
- Every sensitive action has a defined audit event.
- Retention, deletion/anonymization and privacy notice ownership are defined before real collection.

## 8. Non-functional and governance requirements

- Mobile-first, accessible interface with keyboard focus, labels and clear error/empty/loading states.
- HTTPS in production, managed authentication and strong protection for privileged accounts.
- Server-side validation, rate limiting, safe error responses and output encoding.
- Database access must be private and least-privilege; secrets must never enter Git or browser bundles.
- Backups must be encrypted and restoration tested before production.
- Logs and audit events must not contain passwords, OTPs, tokens, full message bodies or unnecessary contact data.
- Privacy purpose, data location, retention, deletion, grievance handling and vendor/subprocessor terms require review.
- Synthetic test data only until all gates are approved.

## 9. Current prototype boundary

The current preview may demonstrate screens and sample workflows only:
- Browser-local storage is not a secure database or cloud backup.
- No real login, server-side authorization, backend API or production database exists.
- Role labels do not enforce permissions.
- Browser-local audit entries are not immutable or tamper-proof.
- Report counts and CSV exports are demo-only and must not be treated as live business records.
- Do not enter real customer, employee, financial or confidential information.

## 10. Phase 1 deliverables checklist

| Deliverable | Status |
|---|---|
| Admin modules and priority order | Prepared |
| Actors and intended access boundaries | Prepared |
| Enquiry user stories and journeys | Prepared |
| Enquiry fields and data-minimization rules | Prepared |
| Workflow states and transitions | Prepared |
| Functional acceptance criteria | Prepared |
| Role/permission and data-schema design | Prepared in supporting specifications |
| Security test specification | Prepared in supporting specifications |
| API contract and backend roadmap | Prepared as design documents |
| Cost / provider selection | Deferred to Phase 2 |
| Founder approval of policy-sensitive choices | Pending |
| Real-device/runtime/security testing | Deferred to the testing phase |

## 11. Supporting specifications

- `docs/ENQUIRY_MANAGEMENT_REQUIREMENTS.md`
- `docs/ENQUIRY_DATABASE_DESIGN.md`
- `docs/ENQUIRY_SECURITY_TEST_SPEC.md`
- `docs/ADMIN_DATA_SCHEMA_AND_AUTHORIZATION.md`
- `docs/ADMIN_API_CONTRACT.md`
- `docs/ADMIN_BACKEND_SECURITY_REQUIREMENTS.md`
- `docs/ADMIN_BACKEND_IMPLEMENTATION_ROADMAP.md`
- `docs/ADMIN_PREVIEW_QA_CHECKLIST.md`

These are planning specifications. Their presence does not mean the backend or security controls have been implemented.

## 12. Phase 1 exit decision

**Planning package status: prepared.** The requirements needed to begin provider/cost research are now documented. Founder approval is still required for policy-sensitive decisions such as the final role matrix, exact contact fields, retention period, operational ownership and first production scope.

No vendor has been selected, no external service has been provisioned, no credentials have been created, no real data has been collected, and no money has been spent.

**Next phase:** Phase 2 — technology and cost research only. Compare suitable approaches and their free-tier limits, billing triggers, data region, security, backups, exportability and exit path. Do not create an account or enter payment details during research.
