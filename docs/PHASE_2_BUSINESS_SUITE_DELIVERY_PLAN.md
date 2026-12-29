# Phase 2 — SMARTEJ Business Suite Delivery Plan

**Status:** Phase 2 started — development plan and acceptance gates only. No production backend, account system, payment service, or live data is enabled.
**Budget constraint:** ₹0-first. Do not activate paid services or create billable resources without separate founder approval.
**Current baseline:** `v2/products.html` is a browser-local prototype. Data remains on the current browser/device; it is not a cloud business system.
 
## Implementation status — feature branch (not released)

- **P2.1 calculations:** GST, invoice, and Profit Planner logic extracted into pure functions with automated normal, boundary, invalid-input, and overflow tests.
- **P2.2 data integrity:** collision-resistant record IDs, duplicate SKU/email/invoice checks, CSV formula-injection protection, backup schema validation, and stock movement-to-quantity reconciliation checks are implemented. Automated tests cover malformed and inconsistent backup data.
- **P2.3 reports:** invoice sales are separated from other income to avoid double counting; date-range filters, recorded expenses, net recorded result, and current stock value at recorded cost are implemented with synthetic-fixture tests. Stock valuation is a current snapshot, not historical valuation.
- **P2.4 localization:** fixed the locale dictionary boundary bug that had nested Bengali, Tamil, Telugu, Marathi, and Gujarati dictionaries inside Hindi, leaving those five locales without their own dictionary. All seven non-English dictionaries are now independently initialized; automated coverage checks validate core Business Suite controls and report controls in Odia, Hindi, Bengali, Tamil, Telugu, Marathi, and Gujarati. Real browser language switching, persistence, print views, keyboard, and mobile checks are not yet certified.
- **P2.5 architecture:** requirements and approval gates are documented only. No authentication, cloud backend, production database, or live integrations are built.
- **Release evidence still required:** latest CI result for the current head, real browser/mobile interaction, backup export/restore round-trip in a browser, and manual verification of all eight language switches. No merge or deployment has occurred.


## Phase 2 outcome

Turn the existing Business Suite prototype into a dependable, testable small-business workflow in controlled increments, while keeping the current static website available. Do not describe browser-local demo features as production services.

## Workstream order

### P2.1 — Reliability and calculation correctness
- Extract GST, invoice-total, and Profit Planner calculations into small pure functions that can be unit-tested independently of the page.
- Validate blank, negative, non-finite, and out-of-range inputs explicitly; never silently convert invalid user input into a plausible financial result.
- Use decimal-safe currency rounding at display and persistence boundaries; document the rounding rule.
- Ensure invoice edits/deletes update only their explicitly linked income transaction and cannot create duplicate sales.
- Add automated tests for normal, boundary, invalid, and regression cases.

**Acceptance:** GST-exclusive and GST-inclusive calculations agree with hand-checked examples; invoice subtotal/tax/total are consistent; zero/negative contribution is handled; invalid inputs produce a clear validation state; linked invoice/transaction invariants remain true.

### P2.2 — Inventory and customer data integrity
- Define stable record IDs and validate uniqueness for SKU, invoice number, and customer identifiers where applicable.
- Test stock opening, adjustment, deletion, low-stock threshold, and movement history.
- Add backup/restore validation, malformed-file rejection, and a clear warning before replacing local records.
- Keep CSV export protected against spreadsheet formula injection.

**Acceptance:** stock quantities reconcile with movement records for supported operations; duplicate identifiers are rejected; malformed backups do not overwrite existing data; export/import round-trip preserves supported fields.

### P2.3 — Reports and business insights
- Define exact report semantics: invoice sales, other income, expenses, recorded net result, and stock valuation must not be double-counted.
- Add date-range filters and empty-state handling only after calculations are covered by tests.
- Label all outputs as recorded-data summaries or estimates, not statutory accounts, tax returns, or professional advice.

**Acceptance:** report totals reconcile with source records for synthetic fixtures and clearly disclose exclusions.

### P2.4 — Usability, accessibility, and localization
- Complete all eight locales (English, Hindi, Odia, Bengali, Tamil, Telugu, Marathi, Gujarati) for static and dynamically rendered labels, validation messages, confirmations, tables, and print views.
- Verify language changes without reload and after reload; prevent competing language handlers from overriding each other.
- Test keyboard navigation, focus visibility, mobile layouts, table overflow, and readable error states.

**Acceptance:** automated locale-key coverage passes and each locale is manually checked in a real browser at mobile and desktop widths before release.

### P2.5 — Secure product architecture (separate approval gate)
- Design authentication, organization ownership, role permissions, server-side validation, audit events, backup/restore, privacy notices, and migration strategy.
- Keep secrets out of browser code and Git.
- Use synthetic data only in development.
- Do not connect a provider, create a paid resource, migrate live data, or deploy a backend without separate explicit approval and security review.

**Acceptance:** threat model, permission matrix, negative authorization tests, restore rehearsal, cost review, and independent security review are complete before any production decision.

## Required test matrix

| Area | Minimum scenarios |
|---|---|
| GST | 0%, common rates, 100%, inclusive/exclusive, blank, negative, non-numeric, over-limit |
| Invoice | quantity/price boundaries, duplicate invoice number, edit, delete, linked transaction missing, repeated save |
| Stock | opening quantity, increase/decrease, zero quantity, duplicate SKU, delete, movement history |
| Finance | income, expense, edit, delete, invalid amount/date, invoice-linked transaction protection |
| Backup | export/import round-trip, wrong schema/version, malformed JSON, oversized input, cancellation |
| Reports | empty data, income only, expense only, invoices plus other income, date boundaries, no double counting |
| Localization | all 8 locales, dynamic messages, language switch, reload persistence, print labels |
| Safety | browser storage unavailable/quota exceeded, XSS-like text, CSV formula payloads, no secrets or real personal data |

## Release gates

1. Every code change is isolated on a feature branch and reviewed through a pull request.
2. Automated checks must pass; test failures are fixed before marking a workstream complete.
3. Browser/mobile checks are recorded separately from source/syntax checks.
4. No merge to `main`, GitHub Pages release, paid activation, production database change, or live-data migration occurs without separate explicit approval.
5. Report incomplete checks and limitations honestly; never call the prototype production-ready.

## First implementation slice

Start with P2.1: calculation module extraction and automated tests. Do not expand into live backend work until this slice is validated and the remaining Phase 1 website release gates are cleared.
