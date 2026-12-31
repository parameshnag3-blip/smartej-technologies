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


## Fixed access roles

The Admin Dashboard has exactly three roles: **Founder**, **Manager**, and **Staff**. Founder has full control and is the only role allowed to manage team membership and permissions. Manager operates assigned departments and may receive scoped operational permissions; Manager cannot grant roles/permissions or change Founder-only settings. Staff can perform assigned tasks with least-privilege access and no finance or team-permission administration. The backend must enforce these limits server-side; hiding UI controls is not authorization.


## Permanent access roles

The dashboard has exactly three access roles: **Founder**, **Manager**, and **Staff**. Founder alone controls organization settings and team/permission grants. Manager operates assigned departments and coordinates Staff tasks but cannot grant roles or permissions. Staff performs assigned work only. Role checks must be enforced server-side, with deny-by-default permissions and organization isolation.
