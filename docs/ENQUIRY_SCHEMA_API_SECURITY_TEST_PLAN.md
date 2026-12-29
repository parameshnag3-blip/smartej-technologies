# SMARTEJ TECHNOLOGIES — Enquiry Schema, API & Security Test Plan

**Status:** Architecture proposal only. No database objects, API endpoints, edge functions, or real enquiry records have been created. This plan must be reviewed before implementation.

## 1. Architecture boundary

Recommended first implementation:
- Public website sends contact form data to a server-side endpoint (for example, a Supabase Edge Function).
- The endpoint validates and normalizes input, applies abuse controls, and inserts only permitted fields using a narrowly scoped database operation.
- The admin web app authenticates with Supabase Auth.
- Every staff read/write is checked by PostgreSQL RLS and trusted server-side authorization.
- The browser never receives a service-role key or database password.
- Keep development, staging, and production projects separate. Start with synthetic test data only.

Do not allow unrestricted anonymous INSERT/SELECT/UPDATE/DELETE on the enquiries table. Do not use client-side role flags as authorization.

## 2. Proposed relational schema

### enquiries
| Column | Type | Rule |
|---|---|---|
| id | uuid | Primary key, generated server-side |
| reference_code | text | Unique opaque public reference; not sequential |
| name | text | Required, trimmed, 1–100 chars |
| email | text | Required, normalized, max 254 chars |
| phone | text | Optional, normalized, max 32 chars |
| company_name | text | Optional, max 160 chars |
| product_id | uuid | Nullable FK to products; only approved/public products accepted |
| subject | text | Required, 1–160 chars |
| message | text | Required, 1–5000 chars; plain text |
| source | text | Server allow-list, e.g. website_contact |
| status | text | new, in_review, waiting_for_customer, qualified, converted, closed, spam |
| priority | text | normal, high, urgent; default normal |
| assigned_to | uuid | Nullable FK to admin_profiles |
| created_at | timestamptz | Server-generated |
| updated_at | timestamptz | Server-generated |
| closed_at | timestamptz | Server-generated on close |
| consent_version | text | Version of notice displayed to submitter |
| retention_until | timestamptz | Set by approved retention policy |

Constraints: status and priority allow-lists; length checks; product foreign key; indexes on created_at, status, assigned_to, and reference_code. Email must not be used as a public identifier. Avoid storing IP addresses or user-agent strings unless a documented abuse/security need and retention limit justify them.

### enquiry_notes
- id UUID primary key; enquiry_id FK; author_id FK to admin_profiles; body plain text (1–4000 chars); created_at server-generated.
- Internal only. Never returned by public APIs or notification templates.
- No update/delete for ordinary staff. If correction is required, append a follow-up note or use a privileged audited correction workflow.

### enquiry_status_history
- id UUID primary key; enquiry_id FK; old_status; new_status; actor_id; reason_code; created_at server-generated.
- Append-only to application roles. Written in the same database transaction as the status change.
- Do not accept actor_id from the browser; derive from the authenticated server context.

### enquiry_assignments (optional for first release)
- id UUID; enquiry_id; assigned_to; assigned_by; created_at; ended_at.
- Retain assignment history; current assignment remains on enquiries.assigned_to.
- May be deferred if status history and audit events are sufficient for the first release.

### audit_events
Reuse the central audit model only after its append-only behavior and trusted writer are reviewed. Record action, actor, target, timestamp, and minimal safe metadata. Never log OTPs, tokens, passwords, secrets, or full enquiry message bodies.

## 3. Database integrity and transaction rules

- Generate UUIDs, public references, actor IDs, and timestamps on the trusted server/database side.
- Add foreign keys with deliberate delete behavior; prefer restricted deletion for enquiries and referenced staff.
- Use a single transaction for status update + status history + audit event.
- Use a single transaction for assignment update + assignment history + audit event.
- Do not hard-delete enquiries in normal staff workflows. Use close/spam states and an approved retention purge process.
- Restrict updates to an explicit allow-list of columns; staff cannot change created_at, actor IDs, reference_code, retention policy, or consent version.
- Prevent status changes outside the allowed transition matrix.
- Ensure indexes support queue views and do not index unnecessary personal data.
- Define backup, restore, retention, and deletion behavior before real data.

## 4. Proposed status transitions

- new → in_review, spam, closed
- in_review → waiting_for_customer, qualified, converted, closed, spam
- waiting_for_customer → in_review, qualified, closed
- qualified → in_review, converted, closed
- converted → closed
- closed → in_review only through a privileged reopen action with a reason
- spam → closed only through a privileged review action

All transitions must be checked server-side and recorded. This is a proposed workflow; business owners must approve it before implementation.

## 5. API contract (proposed)

### Public endpoint: POST /api/public/enquiries
Request JSON:
- name (required string)
- email (required string)
- phone (optional string)
- company_name (optional string)
- product_slug (optional string)
- subject (required string)
- message (required string)
- consent_version (required string matching the currently published notice)

Server behavior:
1. Enforce content-type, request size, field types, length limits, and normalization.
2. Verify consent version is currently accepted.
3. Resolve product_slug only to an approved public product.
4. Apply rate limits and bot/spam controls.
5. Create enquiry with server-owned fields (status=new, priority=normal, source=website_contact, generated reference and timestamps).
6. Write audit event without copying full personal message into metadata.
7. Return 202/201 with a generic acknowledgement and opaque reference code.

Response example:
{ "accepted": true, "reference_code": "opaque-reference" }

Do not disclose whether an email already exists, internal status, assignment, staff notes, database UUID, or other enquiries.

### Staff endpoint: GET /api/admin/enquiries
- Requires valid Auth session and active admin profile/role.
- Supports bounded pagination, allow-listed filters (status, assigned_to, date range), and safe sort keys.
- Support Agent sees assigned enquiries only; Operations Admin sees approved queue scope; Founder sees all.
- Do not return internal notes unless separately authorized and requested.

### Staff endpoint: GET /api/admin/enquiries/{reference}
- Return only fields permitted for the caller's role and scope.
- Apply the same authorization to every nested resource and note.

### Staff endpoint: PATCH /api/admin/enquiries/{reference}
Allowed operations only:
- change status with reason code;
- assign/reassign to an eligible active staff account;
- change priority if role permits;
- add internal note through a separate append-only operation.

Reject arbitrary object updates and unknown fields. Derive actor identity from the verified session. Use optimistic concurrency (updated_at/version) to avoid overwriting another staff member's changes.

### Export endpoint
Defer bulk export from initial release. If later approved: Founder/Operations Admin only, explicit purpose, bounded filters, minimized fields, audit event, and no public URL to an unprotected file.

## 6. Role and row-level access matrix

| Role | List/view personal enquiry details | Assign | Change status | Internal notes | Export |
|---|---|---|---|---|---|
| Founder / Super Admin | All | Yes | Yes | All | Later, audited |
| Operations Admin | Approved operational queue | Yes | Yes | Yes | Later, audited |
| Support Agent | Assigned only | No by default | Assigned only | Assigned only | No |
| Product Manager | No by default; scoped access only if separately approved | No | No | No | No |
| Content Manager | No | No | No | No | No |
| Read-only Analyst | Aggregate-only, de-identified | No | No | No | No |

Every row must be enforced at the database/API layer. UI navigation is not a permission boundary. RLS policies must fail closed if profile/role lookup fails.

## 7. Abuse, input safety, and privacy

- Rate-limit by multiple signals at the server edge; do not rely only on client-side timers.
- Use bot challenge only where proportionate; do not make accessibility impossible.
- Validate and normalize on the server. Escape output on rendering; never render message as HTML.
- Apply request/body size limits and safe error handling.
- Prevent email header injection; notifications must use a trusted mail provider and fixed templates.
- Avoid exposing detailed stack traces or database errors to public callers.
- Minimize personal data in logs and monitoring.
- Define privacy notice, purpose, retention period, deletion workflow, processor/subprocessor review, and incident response with qualified advice before production.
- Do not claim legal compliance solely because the data is stored in an India region.

## 8. Security test plan

### Authentication and baseline
- Anonymous SELECT/UPDATE/DELETE on enquiries: denied.
- Anonymous direct table INSERT: denied; only the narrow public endpoint can create.
- Authenticated user with no active admin profile: denied.
- Suspended admin: denied even with a valid session.
- Invalid/expired/revoked session: denied.

### Role tests
- Support Agent reads own assigned enquiry: allowed.
- Support Agent reads another agent's enquiry: denied.
- Support Agent assigns/reassigns: denied.
- Product Manager, Content Manager, Read-only Analyst read personal enquiry details: denied.
- Read-only Analyst mutation: denied.
- Operations Admin permitted queue actions: allowed only within approved scope.
- Founder privileged actions: allowed only with required MFA assurance.

### Data integrity and abuse
- Public caller attempts to set status, priority, assigned_to, actor_id, created_at, or staff note: rejected/ignored safely.
- Invalid status transition: rejected.
- Unknown fields and malformed JSON: rejected.
- Oversized body, invalid email, invalid consent version, unknown/private product slug: rejected.
- Script/HTML payload stored as plain text and safely rendered.
- Rate-limit threshold and bot controls verified.
- Concurrent staff updates do not silently overwrite each other.
- Audit event and business mutation are atomic; clients cannot alter audit history.
- No secrets or personal message content leak through logs, browser bundle, error response, or notification preview.

### Operational tests
- Backup and restore tested in disposable project.
- Retention purge only removes records eligible under approved policy and writes an audit trail.
- Monitoring alerts on unusual submission volume and repeated auth failures.
- Recovery and incident-response runbook exercised.

## 9. Delivery gates

1. Approve fields, status transitions, role matrix, privacy notice, and retention policy.
2. Verify provider pricing, region, subprocessors, backup behavior, and data-processing terms.
3. Create a disposable development project only after explicit owner approval.
4. Implement schema and RLS; run all negative tests before connecting UI.
5. Implement public endpoint and abuse controls; test with synthetic data.
6. Implement staff APIs and audit transactions.
7. Complete independent security/privacy review.
8. Only then consider staging with limited, approved data; production requires a separate approval.

## 10. Explicit non-claims

This document does not create database tables, endpoints, Edge Functions, email delivery, a live admin login, or a working enquiry form. PR #42 remains an unexecuted draft migration and must be reviewed independently. No real customer data should be entered until all gates pass.
