# SMARTEJ TECHNOLOGIES — Phase 1 Release Readiness

**Status:** Working checklist; not evidence that the product is production-ready.  
**Budget constraint:** Complete review and prototype validation with free tools only. Do not add paid services, API keys, billing, or hosting.

## Current verified boundary

The consolidated admin dashboard in PR #62 is a browser-only preview using fictional/sample data and localStorage. It is not a production admin system. It has no deployed authentication, backend, database, server-side authorization, immutable audit service, or live analytics. The SQL/RLS material is a design draft and has not been executed against PostgreSQL. Static source checks do not replace browser, accessibility, responsive, or security testing.

## Work sequence

### A. Baseline and safe review
- [ ] Record the current `main` commit and deployed website version.
- [ ] Review every open Phase 1 PR and identify duplicate/overlapping changes.
- [ ] Compare PR #62 with `main`; resolve conflicts on a review branch, not by force-pushing.
- [ ] Keep sample data clearly labelled and never enter real customer, identity, payment, or contact data.

### B. Website and navigation
- [ ] Check every top-level page on mobile and desktop.
- [ ] Check all navigation links, buttons, forms, empty states, error states, and back links.
- [ ] Confirm no dead links, placeholder actions presented as live actions, or misleading success messages.
- [ ] Check keyboard focus, readable labels, contrast, zoom, and narrow-screen overflow.
- [ ] Verify public website content does not claim unavailable services or capabilities.

### C. Admin preview modules
- [ ] Dashboard overview and cross-section search.
- [ ] Product catalogue: create/edit/archive demo flows and validation.
- [ ] Billing/invoice demo: clearly marked fictional; no payment processing or statutory invoice claims.
- [ ] Customer demo: fictional aliases only; no real personal data.
- [ ] Enquiries: valid status transitions and assignment preview.
- [ ] Support: valid status transitions and assignment preview.
- [ ] Content workflow: draft/review/approval/publish states clearly labelled as demo.
- [ ] Team/roles: role labels clearly marked illustrative; no claim of enforced permissions.
- [ ] Audit log: demo-only and explicitly not immutable/server-side.
- [ ] Reports: totals reconcile with sample records; CSV exports contain expected columns and safe values.

### D. Security and privacy boundary
- [ ] No secrets, API keys, passwords, OTPs, or tokens committed to the repository.
- [ ] No real personal or payment data in demo fixtures, screenshots, or exports.
- [ ] Untrusted text is rendered as text, not executable HTML.
- [ ] UI-only role checks are not described as security controls.
- [ ] Production access control is blocked until server-side authorization is implemented and tested.
- [ ] SQL/RLS draft receives independent review and real database tests before use.

### E. Automated and manual validation
- [ ] Run available static checks and record exact commands/results.
- [ ] Run browser interaction tests for each module.
- [ ] Test current Android mobile viewport and a desktop viewport.
- [ ] Test keyboard-only navigation and basic screen-reader labels.
- [ ] Test invalid input, empty data, long text, and CSV edge cases.
- [ ] Record each defect with reproduction steps, expected result, actual result, and severity.
- [ ] Re-test fixed defects and attach evidence.

### F. Release gate
- [ ] All critical/high defects resolved or explicitly blocked from release.
- [ ] No merge until the PR diff, checks, and manual results are reviewed.
- [ ] No deployment until the merged build is checked on the live site.
- [ ] Mark Phase 1 complete only when the above evidence is available.

## Phase 2 — separate approval and implementation

Only after Phase 1 review: select a free-tier-compatible backend/identity/database approach, verify current free-tier limits and data-location/privacy implications, implement server-side permissions, run migrations in a disposable test database, add automated security tests, and document a rollback/backup plan. Do not connect real users or payments until security and legal requirements are reviewed.

## Completion reporting template

For each item report one of: **PASS**, **FAIL**, **BLOCKED**, or **NOT TESTED**. Include evidence (commit, test output, screenshot, or reproduction steps). Do not report a feature as complete solely because its UI exists.


## Related review documents and current blockers

- PR #64 `docs/PRODUCTION_LAUNCH_READINESS.md` is the broader production launch gate. Use this Phase 1 checklist for hands-on website/admin-preview acceptance; use PR #64 for backend, operations, payment, and final launch gates.
- PR #66 `docs/PR65_ADMIN_FOUNDATION_STATIC_SECURITY_REVIEW.md` records unresolved security findings in the proposed PR #65 admin migration. The migration remains unexecuted and must not be treated as approved.
- The latest available automated checks are source-level/disposable-environment evidence only. Android/browser interaction QA, live-site verification, independent security review, and production configuration checks remain NOT TESTED or BLOCKED until evidence is collected.
- PR #62's eight-locale source guard checks file metadata and locale links; it does not establish translation quality or rendered/mobile behavior.

## Evidence status snapshot (2026-12-25)

| Area | Status | Evidence boundary |
|---|---|---|
| Eight homepage locale source files | PARTIAL PASS | Source guard only; no translation or browser validation |
| Admin preview source/CI checks | PARTIAL PASS | Automated source checks; browser interaction QA not run |
| Disposable SQL/RLS candidate tests | PARTIAL PASS | Synthetic disposable fixtures; not deployed Supabase/PostgREST proof |
| Android and desktop browser QA | NOT TESTED | Requires actual browser/device session |
| Production backend, auth, backups, payments | BLOCKED | Not provisioned or approved |
| Independent security/privacy review | NOT TESTED | External review still required |

Do not convert PARTIAL PASS, NOT TESTED, or BLOCKED into a production-ready claim.
