# Enquiry Management — First Production Module Requirements Pack

**Project:** SMARTEJ TECHNOLOGIES  
**Status:** Draft for Founder review — not approved and not implemented  
**Budget:** ₹0 planning only. No vendor, account, payment method, paid service or deployment is authorized.  
**Data rule:** Synthetic records only until privacy, security, hosting and release gates are approved.

## 1. Purpose and boundary

Build one secure enquiry workflow as the first future backend vertical slice. It should let an authorized team receive, assign, track and resolve business enquiries without exposing unrelated records or unnecessary contact information.

This is a requirements document only. The current Admin Dashboard is a browser-only prototype; it has no real authentication, API, database, server-side permissions or persistent business records.

**In scope:** create an enquiry from an approved intake source; list/view records within caller scope; assign/reassign; update status and short internal summary; server-generated audit events; aggregate counts without contact details.

**Out of scope:** bulk export; automated email/SMS/WhatsApp; payments or contracts; attachments; customer portal; AI scoring/automatic assignment; multi-company tenancy unless separately approved.

## 2. Proposed role and access matrix

These roles are proposals, not approved policy. Every permission and record scope must be enforced by the backend on every request. Default is deny.

| Action | Founder Admin | Operations Admin | Assigned Operations User | Analyst |
|---|---:|---:|---:|---:|
| View aggregate counts | Yes | Yes | Limited | Yes |
| Create enquiry | Yes | Yes | If approved | No |
| List enquiries | All approved scope | Team scope | Assigned only | Aggregate only |
| View contact details | All approved scope | Team scope | Assigned only | No |
| Edit subject/summary | Yes | Team scope | Assigned only | No |
| Change status | Yes | Team scope | Assigned only | No |
| Assign/reassign owner | Yes | Team scope | No | No |
| View detailed audit | Yes | Limited operational events | Own relevant events, if approved | No |
| Export records | Not in first release | Not in first release | No | No |

**Founder approval required:** confirm role names, whether operations users may create enquiries, whether operations admins see the whole team, and whether analysts need aggregate access.

## 3. Minimum data dictionary

Collect only what is necessary. Contact fields are personal data; never use real details in the prototype or tests.

| Field | Required? | Rule / purpose |
|---|---|---|
| Internal ID | System | Opaque UUID/ULID; server-generated |
| Reference code | System | Unique human-readable code; not a secret |
| Subject | Yes | Trimmed, length-limited, plain text |
| Message summary | Yes | Short operational summary; avoid unnecessary sensitive details |
| Source | Yes | Allowlist such as website, phone, referral, manual |
| Status | Yes | Server-enforced workflow state |
| Assigned user ID | No at creation | Must reference an active eligible user |
| Contact name | Optional | Only if needed to respond |
| Contact email | Optional | Validate/normalize if collected |
| Contact phone | Optional | Normalize if collected; do not require both without a documented need |
| Created/updated timestamps | System | UTC, server-generated |
| Created/updated by | System | Authenticated actor ID |
| Version | System | Optimistic concurrency; prevent silent overwrites |
| Resolved timestamp | System | Set/cleared by server on valid transitions |

Do not collect Aadhaar, government IDs, passwords, OTPs, payment credentials, bank details, health details, precise location or unrelated personal information. Before real collection, approve purpose, notice, lawful basis, access, retention, deletion and complaint handling with qualified review.

## 4. Workflow states and transitions

Proposed states: **New → In Progress → Waiting → Resolved → Closed**.

Allowed transitions:
- New → In Progress
- In Progress → Waiting or Resolved
- Waiting → In Progress or Resolved
- Resolved → In Progress (reopen with reason) or Closed
- Closed → no ordinary edits; reopening requires an explicitly approved privileged process

Every transition is validated server-side and records actor, previous/new state, timestamp and reason where required. Assignment changes are separate audited actions. Status update and audit event must be transactional. Stale versions return conflict rather than overwriting newer work.

## 5. User stories and acceptance criteria

### EM-01 — Create enquiry
- Unauthenticated requests are rejected; users without create permission are denied.
- Required fields, lengths and allowlisted source/status are validated server-side; unknown fields are rejected.
- Server generates ID, reference code, timestamps and actor fields.
- Idempotency protection prevents duplicate creation on safe retries.
- Audit event is created without logging full message/contact data.

### EM-02 — List enquiries
- Every query applies server-side team/assignment scope; client filters cannot broaden access.
- Pagination has a safe default and hard maximum.
- Response contains only fields needed for the list.
- Analyst receives aggregate data only, never contact details or row-level records.

### EM-03 — View details
- Backend checks permission and record scope for each requested ID.
- Changing URL/body IDs cannot expose another user's enquiry.
- Contact fields are returned only to roles with explicit permission.
- Out-of-scope records may return the same safe not-found response as missing records.

### EM-04 — Update summary
- Only permitted fields can change; server validates length and rejects markup as executable content.
- Update requires expected version; stale version returns conflict.
- Updated-by and updated-at are server-generated; audit event records minimal metadata.

### EM-05 — Change status
- Only listed transitions are accepted; invalid transitions leave data unchanged.
- Resolved timestamp is set/cleared consistently by server.
- Every successful transition creates an audit event.

### EM-06 — Assign enquiry
- Actor needs assignment permission for the record scope.
- Target must be active and eligible for the relevant team.
- Client cannot assign arbitrary users or grant permissions.
- Old/new assignee and actor are recorded in audit metadata; assignment and audit write succeed/fail together.

### EM-07 — Audit and privacy
- Events are server-generated; ordinary users cannot edit/delete them.
- Events include actor, action, target, outcome, UTC timestamp and request ID.
- Passwords, OTPs, session tokens, full message bodies and unnecessary contact data are never logged.
- Retention and privileged purge process are approved before production.

## 6. Synthetic acceptance test matrix

Use fictional identities only, such as user_ops_01, user_ops_02, user_admin_01 and user_analyst_01.

| Test | Action | Expected result |
|---|---|---|
| AT-01 | Anonymous user requests list | 401; no records |
| AT-02 | Analyst requests enquiry detail | 403/404; no contact fields |
| AT-03 | Ops user 01 requests record assigned to ops user 02 | Denied; no record data |
| AT-04 | Ops user 01 lists enquiries | Assigned/approved scope only |
| AT-05 | Submit unknown status | 422; database unchanged |
| AT-06 | Attempt New → Closed | 422; database unchanged |
| AT-07 | Assigned user updates valid summary | Success; version increments; audit event exists |
| AT-08 | Submit stale expectedVersion | 409; newer record unchanged |
| AT-09 | Unauthorized user attempts assignment | 403; assignee unchanged |
| AT-10 | Assign to suspended user | 422; assignment unchanged |
| AT-11 | Add role/permission fields to create body | 422; no privilege change |
| AT-12 | Submit HTML/script in summary | Safely rejected or stored as plain text; never executed |
| AT-13 | Retry create with same idempotency key | One enquiry only |
| AT-14 | Force audit write failure in test | Entire transaction rolls back |
| AT-15 | Analyst requests aggregate counts | Counts only; no names/emails/phones/row IDs |
| AT-16 | Filter using another user's owner ID | Scope remains enforced; no leak |
| AT-17 | Trigger API error | Generic safe message; no stack trace/SQL/secrets |
| AT-18 | Inspect audit events | Events exist; no password/OTP/token/full contact payload |

## 7. Non-functional and security requirements

- HTTPS in production; secure session lifecycle and MFA for privileged users.
- Backend is the only trusted authorization boundary; database is not directly exposed to public browser clients.
- Rate limits, request-size limits, safe errors, security headers and server-side schema validation.
- Parameterized database queries; output encoding; CSRF protection when cookie sessions are used.
- Logs redact secrets and unnecessary personal data.
- Encrypted/restricted backups with a tested restore process.
- Separate development, test and production environments.
- Accessibility, responsive UI, keyboard and screen-reader testing before release.
- No real data until privacy, retention, deletion and incident-response procedures are approved.

## 8. Delivery gates

1. Founder approves first workflow, role matrix, fields, retention and acceptance criteria.
2. Compare at least two backend/database/identity options; document free-tier limits, billing triggers, data region, export, backup and exit path. No account/payment setup without approval.
3. Only after approval, implement secure identity, server-side permissions, private database, migrations, secrets and test environments.
4. Implement EM-01 through EM-07 using synthetic data and automated positive/negative tests.
5. Complete manual device/browser checks, authorization review, restore test and security review.
6. Production use requires all approvals and explicit Founder release authorization.

## 9. Current completion status

- [x] Draft requirements and proposed role matrix documented.
- [x] Draft data dictionary and state transitions documented.
- [x] Synthetic acceptance tests defined.
- [ ] Founder approval of roles, workflow and data fields.
- [ ] Vendor and cost comparison.
- [ ] Backend/authentication/database implementation.
- [ ] Automated API and authorization tests.
- [ ] Browser/device and security testing.
- [ ] Production release approval.

**Important:** This is a planning artifact only. It does not create an API, database, authentication, real enquiry handling or a production system.