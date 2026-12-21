# SMARTEJ TECHNOLOGIES — Enquiry Management Backend Design

**Status:** Data and workflow design only. No table has been created and no enquiry/customer data is stored by this document.

## 1. Scope and principles
Build the first useful admin workflow around enquiries received through the public company website. Collect only information needed to respond. Keep public submission separate from staff-only access. Use server-side validation, strict RLS, audit events, rate limits, and retention controls.

## 2. Proposed enquiry record
- `id`: UUID primary key.
- `reference_code`: non-sequential public-safe reference; never expose database IDs.
- `name`: required, length-limited.
- `email`: required for reply; normalized and validated.
- `phone`: optional; normalized only when provided.
- `company_name`: optional.
- `product_key`: optional reference to an approved public product.
- `subject`: required, length-limited.
- `message`: required, length-limited and treated as untrusted plain text.
- `source`: allow-listed channel such as website/contact form.
- `status`: new, in_review, waiting_for_customer, qualified, converted, closed, spam.
- `priority`: normal, high, urgent; default normal.
- `assigned_to`: nullable admin user ID.
- `created_at`, `updated_at`: server-generated timestamps.
- `closed_at`: nullable server-generated timestamp.
- `consent_version`: identifier for the privacy notice presented at submission.
- `retention_until`: calculated according to an approved retention policy.

Do not store payment credentials, government identity numbers, health data, passwords, OTPs, or unnecessary sensitive information in an enquiry.

## 3. Related records
- `enquiry_notes`: internal staff notes, visible only to authorized staff; never included in public responses.
- `enquiry_status_history`: append-only status/assignment changes with actor and timestamp.
- `enquiry_attachments`: defer for initial release. If later required, use private object storage, strict file type/size limits, malware scanning, signed short-lived access, and retention cleanup.

## 4. Public submission boundary
- Browser submits to a server-side endpoint or narrowly scoped database function, not direct unrestricted table writes.
- Public submission may create a new enquiry only; it cannot set status, priority, assignment, staff notes, timestamps, or audit actor.
- Validate all fields server-side, enforce size limits, normalize input, and store message as plain text.
- Add rate limiting, bot protection appropriate to risk, duplicate/spam controls, and monitoring.
- Return a generic acknowledgement and opaque reference. Do not return internal status, assignment, staff notes, or database IDs.
- Never put service-role secrets in browser code.

## 5. Staff authorization model
- Founder/Super Admin: all enquiries and administration.
- Operations Admin: view/manage operational queue, assign and update enquiries.
- Support Agent: only assigned enquiries; can add internal notes and update permitted statuses.
- Product Manager: access only enquiries explicitly scoped to product-related workflow if business need is approved.
- Content Manager and Read-only Analyst: no access to personal enquiry details by default.
- Every read/write permission must be enforced by RLS and trusted server-side checks. UI visibility is not a security boundary.
- A staff member cannot assign an enquiry to themselves or another user unless their role permits it.
- No authenticated user may change their own role or create staff notes through public endpoints.

## 6. Workflow
1. Visitor submits the contact form.
2. Server validates and creates an enquiry with status `new`.
3. System records a server-side creation audit event and sends a generic acknowledgement only after safe acceptance.
4. Operations Admin reviews and assigns the enquiry.
5. Assigned staff records progress using structured status transitions and internal notes.
6. If converted, link to a separate customer/contract record only after that workflow exists and consent/legal basis is reviewed.
7. Close or mark spam with a reason code; apply retention and deletion rules.

## 7. Audit and notification rules
- Audit create, read of sensitive records where appropriate, assignment, status changes, exports, and deletion/retention actions.
- Audit records must be append-only to application roles; prevent staff from changing historical events.
- Keep secrets and unnecessary message content out of logs.
- Notifications should contain minimal information and link staff to the authenticated admin system; do not include full enquiry messages in email subject/body by default.

## 8. Security and privacy acceptance tests
- Anonymous users cannot list, read, update, or delete existing enquiries.
- Anonymous submission cannot set privileged fields or inject internal notes.
- Authenticated users without an active admin role are denied.
- Support Agent cannot access another agent's unassigned enquiries.
- Content Manager and Read-only Analyst cannot see personal enquiry details.
- Staff cannot alter actor IDs, timestamps, role assignments, or audit history.
- Malformed/oversized inputs are rejected; HTML/script content is rendered as plain text.
- Rate limits and spam controls operate at the server/API boundary.
- Exports are role-restricted, audited, and minimize personal data.
- Retention/deletion behavior is tested and documented.

## 9. Phased delivery
**Phase A — minimum useful release:** public contact submission, staff queue, assignment, status changes, internal notes, audit events, basic search, controlled export.
**Phase B:** product linkage, templates, notification preferences, reporting.
**Deferred:** attachments, customer portal, automated AI classification, bulk messaging, integrations.

## 10. Decisions required before implementation
- Approve exact fields and privacy notice/consent wording.
- Approve retention period and deletion process with qualified legal advice.
- Confirm data location, subprocessors, backup behavior, and cost.
- Select public endpoint architecture and spam protection.
- Finalize role matrix and RLS policy tests.
- Approve email provider and minimal notification content.

**No production activation:** This document is not an implementation, legal assessment, or assurance of compliance with Indian privacy law. Use synthetic data in a disposable development environment until security and privacy reviews pass.
