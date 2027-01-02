# SMARTEJ TECHNOLOGIES — Admin System Architecture

**Status:** Development foundation implemented; full Admin application not yet production-ready  
**Version:** 0.1  
**Principle:** Secure the data and permissions before connecting live customer or company records.

## 1. Purpose

The Admin Console will become the internal control room for SMARTEJ TECHNOLOGIES. It should manage enquiries, products, website content, support requests, team access and operational reporting. It must not be treated as a public customer feature.

The current `v2/admin-preview.html` is a static visual preview with illustrative figures only. It has no protected admin functions. A separate `v2/admin-console.html` sign-in page now uses Supabase Auth and checks the active Founder / Manager / Staff membership against a development Supabase project. The development schema has 12 public tables, RLS on all 12, 39 policies, and no anonymous table grants. The sign-in page does not yet expose operational CRUD modules.

## 2. Proposed roles and permissions

| Role | Allowed scope |
| --- | --- |
| Founder / Super Admin | Full administration, role assignment, security settings and audit review |
| Operations Admin | Enquiries, support queue and operational status; no security or role administration |
| Product Manager | Product catalogue, product status and release notes |
| Content Manager | Approved website content and announcements |
| Support Agent | Assigned support requests and customer replies only |
| Read-only Analyst | Approved aggregate reports; no personal data export |

Use least privilege. A role must not grant more access than its job requires. The three initial roles are Founder, Manager and Staff; permissions must be enforced server-side for every action. Role changes and privileged actions must be logged. Do not create shared admin accounts.

## 3. Main modules

1. **Overview:** verified totals, service health, recent authorized activity.
2. **Enquiries:** receive, assign, label, respond, close and record consent/source.
3. **Products:** create and update product descriptions, availability and release status.
4. **Website Content:** draft, preview, approve and publish content with revision history.
5. **Support:** ticket ownership, status, priority and response history.
6. **Team & Roles:** invite, suspend and change role for team members; Super Admin only.
7. **Reports:** aggregate enquiries, product usage and operational trends. Revenue metrics appear only after a verified billing source exists.
8. **Audit & Security:** searchable record of sign-ins, role changes, exports, publishing and destructive actions.

## 4. Data model (initial)

- `admin_users`: identity-provider user ID, display name, status, created timestamp.
- `admin_roles` / `admin_user_roles`: named roles and assigned permissions.
- `enquiries`: contact details, message, source, consent state, status, assignee and timestamps.
- `products`: name, description, category, visibility and release state.
- `content_pages`: slug, draft content, publication state, author and revision.
- `support_tickets`: requester reference, issue, priority, status, assignee and timestamps.
- `audit_events`: actor, action, target type/ID, timestamp and safe metadata.

Avoid collecting data that is not needed. Define retention and deletion rules before collecting personal information. Never store passwords, payment card data, or authentication secrets in application tables or logs.

## 5. Security requirements (release blockers)

- Use a maintained authentication provider; never build password storage from scratch.
- Require multi-factor authentication for privileged administrators where supported.
- Enforce authorization on the server/database for every read and write. Hiding buttons in the browser is not access control.
- Use row-level/data-level policies and deny access by default.
- Protect sessions, use HTTPS, secure cookies, expiry and revocation.
- Validate all inputs on the server; rate-limit sign-in and public enquiry endpoints.
- Protect against CSRF, XSS, injection, insecure direct object references and mass assignment.
- Keep secrets in server-side environment/secret storage, never in HTML or public JavaScript.
- Log security-relevant actions without logging passwords, tokens or unnecessary personal data.
- Back up data, encrypt backups where supported, and test restoration.
- Provide account suspension, access review and incident response procedures.
- Publish a clear privacy notice and lawful purpose/retention process before collecting real personal data.

## 6. Recommended implementation sequence

### Phase A — Requirements and prototype
- Keep the static dashboard preview clearly marked as demo.
- Agree on role matrix, module workflows and minimum data fields.
- Use fictional sample data only.

### Phase B — Secure foundation
- Select a backend and managed authentication provider after reviewing current pricing, data location, security features and export/backup options.
- Create development and production environments separately.
- Implement authentication, server-side authorization, database policies and audit events before admin CRUD screens.
- Test unauthorized access and role boundaries.

### Phase C — First usable admin release
- Start with enquiries and product catalogue.
- Add content approval and publishing with revision/rollback.
- Add support tickets and basic operational reports.
- Add team management only after access controls are tested.

### Phase D — Operational readiness
- Security review, backup/restore drill, privacy review and accessibility/mobile checks.
- Use limited pilot users and synthetic data first.
- Enable production data only after the release gates pass.

## 7. Acceptance criteria

- Anonymous visitors cannot access admin data or actions.
- Each role can access only its approved records and operations.
- API/database rejects unauthorized requests even if manually called.
- Privileged actions appear in the audit log.
- Failed validation does not partially save records.
- Backup and restore are tested.
- No secrets or personal customer data are exposed in the public repository.
- All live metrics come from a documented, verified source.

## 8. Current limitations

The static GitHub Pages website cannot itself host a trusted admin backend or protect server secrets. The preview page is public and must never be used to enter real credentials or customer data. A development backend and authentication provider are connected, but production isolation, full CRUD modules, broader negative authorization tests, real authenticated end-to-end tests, password recovery completion, session-expiry testing, MFA, backup/restore drills, privacy review and browser/Android QA remain release gates. Do not connect production customer data until those gates are satisfied. No live admin functionality is claimed until those components are implemented and tested.
