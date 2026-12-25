# SMARTEJ TECHNOLOGIES — Admin Backend & Security Requirements

**Status:** Planning specification — not implemented  
**Scope:** Future production admin console and backend  
**Budget constraint:** Design and documentation only for the current ₹0 phase. No paid service, hosting, domain, database, OTP, email or API subscription is approved by this document.

## 1. Purpose and current state

The current `v2/admin-preview.html` is a static, browser-only prototype. It uses fictional sample data and browser localStorage. It has no real sign-in, server, database, customer records, enforceable roles, publishing integration or secure audit trail.

This document defines the minimum requirements before any real business or customer data is introduced. A UI role label, hidden button, JavaScript check or localStorage value is never an authorization boundary.

## 2. Security principles

1. Deny by default; grant only the minimum permissions needed for a job.
2. Authenticate every protected request on the server.
3. Authorize every read and write on the server, for every record and action.
4. Keep secrets and privileged credentials out of browser code, Git history, public repositories and client storage.
5. Collect the minimum personal data required; define purpose, retention and deletion rules before collection.
6. Use HTTPS in production; encrypt sensitive data in transit and at rest using platform-supported controls.
7. Log security-relevant actions without logging passwords, OTPs, session tokens or unnecessary personal data.
8. Backups must be protected and restoration must be tested.
9. Separate development, test and production environments and data.
10. Security incidents must have an owner, response procedure and user-notification assessment.

## 3. Proposed roles and permission boundaries

| Role | Minimum intended scope | Explicitly not allowed by default |
|---|---|---|
| Founder / Super Admin | Manage users, roles, configuration and all approved business modules | Shared accounts; bypassing audit controls |
| Operations Admin | Manage enquiries and operational records assigned to the team | Manage authentication, security settings or grant roles |
| Product Manager | Create and update product catalogue entries | Manage users, support private data or security settings |
| Content Manager | Draft, edit and submit content for review | Publish without approval; manage users |
| Support Agent | View and update assigned support tickets | Browse unrelated customer data or export all records |
| Read-only Analyst | View approved aggregate reports | View unnecessary personal data or change records |

Role names are proposals only. A production permission matrix must be approved by the Founder before implementation. High-risk actions (role changes, exports, publishing, account suspension and security configuration) require explicit permissions and audit events. Super Admin access should be limited to named individuals and protected with MFA.

## 4. Required application architecture

Recommended logical layers; exact vendors and frameworks remain undecided:

- **Public website:** Static public pages; no privileged credentials or admin data.
- **Admin web client:** Authenticated interface only; treats all client state as untrusted.
- **API/backend:** The only trusted enforcement point for authentication, authorization, validation and business rules.
- **Database:** Private network/managed access where possible; no direct browser connection using privileged credentials.
- **Identity/session service:** Secure sign-in, session lifecycle, MFA for privileged accounts and account recovery.
- **Audit service:** Server-generated, append-oriented security and business event records.
- **Backup/monitoring:** Protected backups, restoration checks, error monitoring and security alerts.

GitHub Pages/static hosting alone cannot provide a secure admin backend or server-side authorization. Do not deploy a production admin console that depends on client-side role checks.

## 5. Authentication and session requirements

- Use a maintained identity/authentication solution; do not invent password cryptography or OTP delivery.
- Require MFA for Founder/Super Admin and other privileged roles.
- Store passwords only through a reputable identity provider or a modern, vetted password-hashing implementation on the server.
- Use secure, HttpOnly, SameSite cookies for browser sessions where applicable; set Secure in production.
- Protect state-changing requests against CSRF when cookie-based sessions are used.
- Rotate session identifiers after login and privilege changes; revoke sessions on logout, account suspension, password reset and suspected compromise.
- Apply rate limits and abuse monitoring to sign-in, recovery and verification endpoints.
- Never reveal whether an email/phone account exists in public error messages.
- Recovery must verify control of the account and notify the account owner of sensitive changes.
- Define idle and absolute session expiry before launch.

## 6. Authorization requirements

- Check permissions on every API request and every record, not only when rendering a page.
- Enforce ownership/assignment boundaries for enquiries and support tickets.
- Prevent privilege escalation through modified request bodies, URLs, IDs or browser storage.
- Validate role changes against an allowlist and require an authorized actor.
- Separate approval from publication for content; record who approved and who published.
- Exports require a dedicated permission, purpose and audit event.
- Return only fields required for the user's task; hide sensitive fields at the API layer.
- Automated tests must cover both allowed and denied access for every role and sensitive endpoint.

## 7. Data model — minimum proposed entities

- `users`: internal user ID, identity-provider subject, display name, status, created/updated timestamps.
- `roles` and `permissions`: centrally defined role-to-permission mapping; never trusted from client claims alone.
- `user_role_assignments`: user, role, scope, assigned-by and timestamps.
- `enquiries`: business request, source, status, assigned owner, timestamps and only necessary contact data.
- `support_tickets`: summary, category, priority, status, assigned agent and timestamps; restrict sensitive details.
- `products`: product metadata, visibility, release stage and timestamps.
- `content_items` and `content_revisions`: language, draft, revision, author, reviewer, approval and publication metadata.
- `audit_events`: actor, action, target type/ID, outcome, timestamp, request correlation ID and minimal safe metadata.
- `export_jobs`: requester, purpose, filters, approval where required, result location, expiry and audit reference.

Final schema must be reviewed for data minimization, retention, indexing, access scope and deletion obligations before implementation.

## 8. API behavior requirements

Illustrative route families only; no endpoints are implemented by this document:

- `/auth/*`: sign-in, sign-out, session and recovery through the chosen identity provider.
- `/admin/users/*`: user status and role assignment; restricted to authorized administrators.
- `/admin/products/*`: product catalogue operations.
- `/admin/enquiries/*`: assignment and enquiry lifecycle.
- `/admin/support/*`: assigned ticket operations.
- `/admin/content/*`: draft, review, approval and publish workflow.
- `/admin/reports/*`: permission-filtered aggregate reports.
- `/admin/exports/*`: controlled, audited export jobs.

Every endpoint must define authentication, required permission, record scope, input schema, output fields, rate limits, audit behavior and error responses before coding.

## 9. Audit, privacy and retention

Audit events must be generated by the server, timestamped consistently, access-controlled and protected against ordinary user modification. Record sensitive actions such as sign-in failures, role changes, record exports, approvals, publication, account suspension and security-setting changes. Do not log passwords, OTPs, tokens or full payment credentials.

Before collecting real data, document:
- What data is collected and why.
- Who can access each category.
- Retention period and deletion process.
- User request/complaint handling and incident escalation.
- Applicable Indian privacy, cybersecurity, consumer and sector-specific legal obligations, reviewed by qualified counsel.

## 10. Backups, reliability and incident response

- Automated encrypted backups with restricted access.
- Document recovery-point and recovery-time objectives before launch.
- Perform a restore test before production and at a defined recurring interval.
- Monitor failed sign-ins, permission denials, unusual exports, server errors and service availability.
- Maintain a written incident runbook: contain, preserve evidence, assess affected data, remediate, recover, document and evaluate notification duties.
- Never treat a successful backup job as proof that restoration works.

## 11. Minimum production release gates

Production admin must remain blocked until all are true:

- [ ] Backend and private database exist; public static hosting is not treated as the security boundary.
- [ ] Authentication and privileged-user MFA are enabled and tested.
- [ ] Server-side role and record-level authorization are implemented.
- [ ] Automated positive and negative permission tests pass for every role and sensitive endpoint.
- [ ] Input validation, output encoding, CSRF protections (where applicable), rate limits and secure headers are reviewed.
- [ ] Secrets are stored outside source control and browser bundles.
- [ ] Audit events are server-generated and protected.
- [ ] Data minimization, retention, deletion and privacy notices are approved.
- [ ] Backup restoration has been successfully tested.
- [ ] Independent security review and remediation of critical/high findings are complete.
- [ ] Production monitoring, incident response and named operational ownership are ready.
- [ ] Founder approves the release and any recurring costs explicitly.

## 12. ₹0 phase — safe work allowed now

- Continue UI prototype and documentation using fictional data only.
- Prepare role/permission matrices, data dictionary, API contracts and test cases.
- Run source-level checks and manual browser tests without real customer data.
- Compare free-tier options only as research; do not create paid commitments or store sensitive data in an unreviewed free service.
- Do not request real passwords, identity documents, customer contacts or business-confidential information in the prototype.

## 13. Decisions still required before backend implementation

1. Confirm the first production module and its real business workflow.
2. Approve the role/permission matrix and named account owners.
3. Define data categories, legal basis/purpose, retention and deletion rules.
4. Choose backend, database, identity provider and hosting only after a cost, security, export and lock-in comparison.
5. Approve a budget and recurring-cost ceiling; until then, remain in prototype/documentation mode.

**Release statement:** This is a planning specification, not a security certification or implemented backend. No real customer or employee data should be entered into the current dashboard preview.
