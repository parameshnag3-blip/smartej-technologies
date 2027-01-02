# SMARTEJ Admin Dashboard — Acceptance and Release Checklist

## Purpose and verified baseline

This checklist records the current Admin Dashboard preview at `v2/admin-preview.html`. It distinguishes implemented browser-demo behavior from production capabilities that do not yet exist.

## Current dashboard modules

| Module | Current preview capability | Production gap |
|---|---|---|
| Overview | Sample metrics, activity chart and timeline | Live metrics API and data definitions |
| Product portfolio | Product-stage overview | Authorised catalogue service and publishing integration |
| Catalogue | Add/edit/remove demo catalogue entries | Server persistence, permission checks and publishing |
| Enquiries | Create and update fictional enquiry stages | Intake API, assignment, notifications and privacy controls |
| Customers | Manage fictional aliases and export CSV | Consent, data rights, retention, secure CRM records |
| Support desk | Create fictional tickets and change status | Agent assignment, replies, notifications and service history |
| Content | Create demo content entries and workflow stages | Revision history, approval authority and live publishing |
| Team and roles | Manage proposed demo role labels | Identity, invitations, server-side RBAC and session revocation |
| Audit log | Record sample events in browser storage | Server-generated append-only protected audit service |
| Billing | Maintain fictional invoice entries and export CSV | Legal invoice/tax validation, secure billing API and payment integration |
| Reports | Aggregate browser-demo counts and export summary CSV | Authorised reporting API, verified metrics and export audit |
| Quick links / search | Navigate and search local preview sections/records | Permission-aware navigation and global server search |

## Automated source-level acceptance checks

The current main-branch source was inspected on 2026-12-31:

- HTML document and viewport metadata are present.
- All 14 dashboard navigation destinations have matching anchor targets.
- 89 HTML IDs were found; no duplicate IDs were found.
- Eight interactive forms are present: support, content, enquiry, product, customer, team, audit and billing.
- Ten inline script elements have ten matching closing script tags.
- Dashboard sections for overview, products, catalogue, billing, enquiries, customers, operations, support, content, team, audit, reports and shortcuts are present.
- The mobile layout change is isolated in PR #114 and its Static site checks passed.
- The security-plan documentation is isolated in PR #115; Static site checks and CodeQL passed for that PR.

These are source/CI checks, not proof of successful end-to-end browser behavior.

## Manual QA required before calling the preview complete

Run on a current Android phone and a desktop browser:

1. Open the dashboard at narrow phone width, rotate the phone, and check horizontal overflow.
2. Follow every sidebar navigation link; confirm the correct section is reached and focus remains visible.
3. Search for a known sample record and a section name; clear the search and confirm all content returns.
4. For each of the eight forms, submit valid fictional data, reload, and verify expected browser-local persistence.
5. Test invalid/empty values, duplicate references, maximum-length inputs, delete confirmations and storage-unavailable behavior.
6. Test CSV exports in a spreadsheet; verify columns, UTF-8 text and that formula-like values are neutralised.
7. Confirm reports refresh after changes and that no sample amount or count is represented as actual company performance.
8. Check keyboard-only operation, visible focus, screen-reader labels/status messages and reduced-motion behavior.
9. Clear browser storage and confirm the preview recovers safely with clearly labelled sample data.

## Production release blockers

The preview must not be used for real business operations until all are completed:

- Server-side authentication and secure sessions, including MFA for privileged accounts.
- Deny-by-default server-side permission checks for every API and data operation.
- Organisation/tenant isolation and secure database access.
- User invitation, suspension, recovery and session revocation.
- Protected, append-only audit logging.
- Data retention, consent, backup/restore and incident-response policies.
- Server-side validation, rate limits, CSRF protection and security testing.
- Verified integrations for website publishing, support, billing and reporting.
- Independent browser/mobile QA and security review using synthetic data.

## Safety and change control

- Use fictional data only in the preview.
- Do not enter passwords, API keys, real customer details or payment data.
- No paid provider, backend, database, production data or customer integration is approved by this checklist.
- Keep changes on review branches. Main-branch merge and public deployment remain separate approval gates.
- A passing static check does not establish production readiness.

## Completion definition

The **preview UI** can be marked ready only after the manual QA checklist passes and defects are fixed. The **production Admin Dashboard** can be marked complete only after every production blocker above is implemented and tested. Until then, describe it accurately as a feature-rich browser-only preview.



## Fixed three-role permission acceptance matrix

The dashboard has exactly these three roles: **Founder**, **Manager**, and **Staff**. No fourth role or legacy Owner/Admin/Viewer role is permitted.

| Acceptance area | Founder | Manager | Staff |
|---|---|---|---|
| Company settings and full dashboard control | Allowed | Denied | Denied |
| Invite users, assign/revoke roles and permissions | Allowed | Denied | Denied |
| Department operations | All departments | Founder-assigned departments only | Assigned tasks only |
| Products, enquiries, support and content | Full control | Explicitly scoped permissions | Assigned work only |
| Finance, billing and financial reports | Allowed | Only with explicit Founder-granted scope | Denied |
| Audit log and sensitive exports | Allowed | Only with explicit Founder-granted scope | Denied |
| Access to another organization | Denied | Denied | Denied |

### Role security tests required

- Founder can perform all permitted organization operations and is the only role that can manage team access.
- Manager cannot invite users, assign/revoke roles, grant permissions, alter organization-wide settings, or exceed assigned department scope.
- Staff cannot access finance, team permissions, organization settings, or unassigned records/tasks.
- Unauthenticated requests are denied; missing permissions are denied by default.
- Cross-organization reads and writes are denied for all three roles.
- The last active Founder cannot be removed, suspended, or demoted.
- Permission enforcement is tested at the API/database layer; UI hiding alone does not pass.

**Current backend draft and validation status:** a follow-up Supabase migration now drafts department scopes for Managers/Staff, resource department ownership, exact Staff task assignments, Manager shared-department team visibility, and last-active-Founder protection. The test suite includes 76 structural pgTAP assertions plus 30 synthetic authenticated Founder/Manager/Staff scope assertions. A local Supabase CI workflow has been added on the backend feature branch. These controls remain unmerged. The backend feature PR #117 has now passed 106/106 pgTAP assertions in an isolated local Supabase CI run (76 structural checks + 30 synthetic authenticated Founder/Manager/Staff scope checks). This is not production validation; additional review and any further changes require another passing CI run. Existing rows with no department assignment remain Founder-only.
