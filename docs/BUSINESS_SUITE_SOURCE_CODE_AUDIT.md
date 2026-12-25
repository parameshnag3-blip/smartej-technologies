# SMARTEJ TECHNOLOGIES — Business Suite Source Code Audit

**Review date:** 2026-12-24  
**Scope:** Static source inspection of `v2/products.html` and `v2/admin-preview.html` on the consolidated review branch.  
**Not performed:** Runtime/browser execution, Android device testing, accessibility audit, security penetration testing, or live-data testing.  
**Decision:** Prototype only; do not use with real business/customer records.

## Confirmed current behavior

- Business Suite stores invoices, stock, transactions, customers and stock movements in browser `localStorage`.
- Admin Preview stores module-specific demo data in browser `localStorage`.
- Admin roles and audit events in the preview are illustrative client-side data, not server-enforced permissions or immutable records.
- No backend, secure login, cloud synchronization, payment processing, live AI connection, or statutory GST filing is implemented.
- The Business Suite labels its assistant as an offline/rule-based helper and gives accounting/tax limitations.

## Findings

### CODE-01 — Browser storage is not a backup or secure database (HIGH)
All primary Business Suite records are device/browser scoped. Clearing site data, changing browser/device, storage eviction, or device loss can remove access to records. JSON backup is manual and depends on the user exporting and storing it safely.
**Action:** Keep prototype warning prominent. Before any pilot, implement reviewed server-side storage, authentication, access control, backups and restore drills. Do not market localStorage as cloud storage.

### CODE-02 — Restore/import is a destructive replacement workflow (HIGH)
The restore interface explicitly replaces current local records after confirmation. A malformed or incorrectly selected backup could replace the current dataset if it passes client-side validation.
**Action:** Add a pre-restore downloadable snapshot, a clear record-count preview, schema/version migration, stricter cross-record validation and a recovery test. Keep only synthetic data in the prototype.

### CODE-03 — Invoice and transaction consistency is client-maintained (HIGH)
Invoice save/edit/delete logic updates a linked income transaction in the same browser object. This is useful demo behavior but has no transactional server guarantee, concurrency control, durable audit history or cross-device consistency.
**Action:** In a future backend, use a single database transaction, immutable event/audit record, idempotency key, version check and server-side authorization. Reconcile invoice totals and income entries with automated tests.

### CODE-04 — Financial summaries are not full accounting (HIGH)
The UI itself states that stock cost/COGS and GST liabilities are not automatically reconciled and that the report is not an audited/tax statement. Invoice sales are included as income; the resulting figures must not be treated as statutory profit or tax reporting.
**Action:** Retain the warning in all exports and user-facing screens. Require accountant review and documented accounting rules before production claims.

### CODE-05 — Client-side role labels and audit log are not security controls (HIGH)
The Admin Preview stores role changes and audit events in localStorage. A user can modify browser storage; these controls cannot enforce authorization or prove non-repudiation.
**Action:** Do not connect real records. A future system needs server-side RBAC/ABAC, authenticated actor identity, append-only protected audit storage, privileged-action review and security testing.

### CODE-06 — Date validation needs calendar-level consistency (MEDIUM)
Some demo modules validate dates with a YYYY-MM-DD pattern plus JavaScript Date parsing. Parsing can normalize certain impossible calendar dates depending on runtime behavior.
**Action:** Use a strict UTC round-trip validator (year/month/day equality) consistently for invoice, due-date and transaction inputs; add leap-year and month-boundary tests.

### CODE-07 — Numeric edge cases need consistent bounds (MEDIUM)
Several calculators and forms clamp or coerce invalid numeric input for display, while save paths validate separately. Extreme values, precision/rounding, very large quantities and currency overflow need systematic testing.
**Action:** Define maximum amounts/quantities and decimal precision; use integer minor currency units or a decimal library in production; test NaN, Infinity, empty strings, negative values and upper bounds.

### CODE-08 — Print flow depends on browser popup permission (LOW)
Invoice printing opens a new window and reports a message if the popup is blocked.
**Action:** Test Android Chrome popup behavior and provide a same-tab print fallback or clear user instruction.

## Positive source observations

- User-entered strings in invoice print output and rendered table cells are escaped or assigned through textContent in reviewed paths.
- CSV export helpers include formula-prefix handling for cells that may be interpreted as spreadsheet formulas.
- Storage writes are wrapped in try/catch and the Business Suite generally restores in-memory arrays if persistence fails.
- The UI repeatedly labels browser-only/demo data and warns against treating GST/accounting output as professional advice.

These are source observations only and do not establish absence of other vulnerabilities.

## Required next tests

- [ ] Run static JavaScript/HTML checks on the latest branch head and record the run ID.
- [ ] Execute Business Suite workflows in Android Chrome using synthetic values.
- [ ] Test backup/restore with valid, malformed, oversized, duplicate and inconsistent JSON files.
- [ ] Test invoice create/edit/delete and linked income consistency, including storage failure.
- [ ] Test CSV exports against spreadsheet formula injection payloads.
- [ ] Test date and numeric boundaries across all modules.
- [ ] Test narrow portrait, landscape, large text, keyboard overlap and table overflow.
- [ ] Verify all prototype warnings remain visible and no real-data submission is implied.

## Release decision

**NOT APPROVED** for production use or real customer/business data. Continue only as a browser prototype with fictional data. A successful static CI run does not replace manual device QA, independent security review, accounting review, or founder approval for any production provisioning, merge or deployment.
