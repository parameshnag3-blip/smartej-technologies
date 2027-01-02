# SMARTEJ TECHNOLOGIES — Production Launch Readiness

Last checked: 2026-12-25  
Status: **Preview / pre-production**. This checklist intentionally distinguishes working browser previews from production services.

## Current verified position

- The unified website candidate was merged to the default branch in PR #4.
- The consolidated admin dashboard preview is in draft PR #62 and has a successful static-site CI run.
- The admin preview uses sample data and browser local storage. It is not a production admin system.
- No production backend, live database, real authentication, payment processing, or server-side authorization is verified by this checklist.

## Release gates

### Gate 1 — Website preview
- [ ] Open the deployed website on Android and desktop.
- [ ] Check all navigation links and language routes.
- [ ] Check Services, Products, legal pages, and contact form disclosure.
- [ ] Check layout at narrow mobile widths and slow network conditions.
- [ ] Record and fix broken links, console errors, and visual defects.

### Gate 2 — Admin preview QA
- [ ] Review dashboard, products, invoices, customers, enquiries, support, content, roles, audit log, and reports.
- [ ] Verify search, filters, empty states, and CSV export.
- [ ] Confirm all sample/demo labels are visible.
- [ ] Confirm no real customer or payment data is entered into the preview.
- [ ] Keep PR #62 draft until security and production requirements are met.

### Gate 3 — Production backend and security
- [ ] Select and document the backend architecture and data ownership.
- [ ] Create separate development/staging/production environments.
- [ ] Implement real authentication, password/OTP recovery, and session controls.
- [ ] Enforce authorization on the server/database; never rely on UI role labels.
- [ ] Define database schema, migrations, backups, restore tests, and retention.
- [ ] Add audit events with server-side integrity controls.
- [ ] Add input validation, rate limits, secrets management, and abuse protection.
- [ ] Test access isolation for every role and sensitive record.
- [ ] Complete dependency, security, privacy, and threat reviews.

### Gate 4 — Payments and operations
- [ ] Select a compliant payment provider only after business/KYC requirements are understood.
- [ ] Implement server-verified payment webhooks and idempotency.
- [ ] Test refunds, failures, reconciliation, and customer support workflows.
- [ ] Publish accurate privacy, terms, refund, and contact information.
- [ ] Set up monitoring, error reporting, incident response, and support ownership.

### Gate 5 — Launch approval
- [ ] Complete Android device/browser QA and accessibility checks.
- [ ] Run end-to-end tests against staging.
- [ ] Verify backups and rollback procedure.
- [ ] Confirm legal, privacy, security, and operational owners.
- [ ] Obtain founder approval before production deployment.

## Cost and safety rule

Keep preview and documentation work on free tooling where practical. Do not connect paid services, create billable cloud resources, purchase domains, activate payment processing, or deploy a production backend without an explicit cost review and founder approval.

## Definition of done

The company platform is production-ready only when the production backend, authentication, server-side authorization, database, backups, payment flow (if applicable), monitoring, legal disclosures, and end-to-end tests are implemented and verified. A successful static-site CI run or an interactive browser preview alone does not meet this definition.


## Related Phase 1 evidence

- PR #63 `docs/PHASE1_RELEASE_READINESS.md` is the detailed acceptance checklist for the website and browser-only admin preview. This document remains the higher-level production gate; completion of PR #63 does not by itself authorize production launch.
- PR #66 records unresolved critical/high/medium findings in the proposed admin foundation migration from PR #65. Keep that migration unexecuted until every pre-execution gate and independent review is complete.
- Automated checks on PR branches are limited to source-level checks and disposable synthetic test environments. They do not verify the deployed site's rendered behavior, production identity configuration, real PostgREST exposure, backups, or live-data isolation.

## Current stop conditions (2026-12-25)

- Android/mobile and desktop browser interaction QA: **NOT TESTED**.
- Production database, authentication, server-side authorization, backups, and payment operations: **NOT PROVISIONED / NOT VERIFIED**.
- PR #65 admin foundation migration: **NOT APPROVED FOR EXECUTION** by the static review in PR #66.
- Independent security/privacy review and legal/operational sign-off: **NOT COMPLETED**.

A public website or browser demo may be presented only with accurate preview/demo disclosures. Do not use real customer or financial data or describe the platform as production-ready while these gates remain open.
