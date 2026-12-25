# Business Suite Validation Matrix

**Status:** Test scripts and source-level validation coverage assembled; execution is pending.
**Scope:** SMARTEJ BUSINESS browser prototype only. No production backend, cloud database, secure login, or deployment is included.

## Automated validation coverage

The following six Node.js test scripts are wired into `.github/workflows/site-check.yml`:

| Area | Test file | Scenarios described by the script | Execution status |
|---|---|---:|---|
| GST calculator | `scripts/test-gst-calculator.mjs` | 9 | Pending |
| Stock input | `scripts/test-stock-validation.mjs` | 13 | Pending |
| Backup restore | `scripts/test-backup-validation.mjs` | 10 | Pending |
| Customer management | `scripts/test-customer-validation.mjs` | 8 | Pending |
| Invoice & billing | `scripts/test-invoice-validation.mjs` | 14 | Pending |
| Income & expenses | `scripts/test-transaction-validation.mjs` | 15 | Pending |
| **Total** | **6 scripts** | **69** | **Not yet verified by a CI run** |

These numbers describe test cases in the scripts; they are not a claim that the tests have passed. The current branch has no confirmed workflow run or combined commit status for the latest changes.

## Manual runtime QA still required

Run on Android Chrome and desktop Chrome using synthetic records only:

1. Fresh launch and first-use experience.
2. Create, edit, delete and refresh persistence for customers, stock, invoices and transactions.
3. Invoice creation/edit/deletion and matching linked income record consistency.
4. Prevent direct edit/delete of invoice-linked income transactions.
5. Date, numeric, rounding, GST and large-value boundaries.
6. Backup export; restore preview/confirmation; cancel; malformed, duplicate and inconsistent backup rejection.
7. Browser storage unavailable/quota exceeded behavior and recovery.
8. CSV export formula-injection behavior.
9. Invoice print and popup-blocked behavior.
10. Responsive layout, keyboard/focus, labels and accessible error messages.
11. Refresh/reopen and localStorage persistence on the same browser.
12. Confirm no customer information or credentials are used during prototype testing.

Record each manual case as PASS/FAIL with device, browser version, date, and defect reference. Do not mark any case passed without executing it.

## Release blockers and prototype boundaries

- Browser data is stored in localStorage; it is not a secure or backed-up cloud database.
- No secure server-side authentication or role enforcement exists in the static Admin Preview.
- No production backend, payment gateway, live AI model, GST filing integration, or automatic messaging exists.
- Accounting and profit summaries are basic record summaries, not certified accounting.
- Security review findings in `docs/SECURITY_DEFINER_EFFECTIVE_PRIVILEGE_REVIEW.md` and actual target-environment checks remain unresolved.
- Synthetic PostgreSQL/PostgREST CI fixtures, if/when green, do not certify a production Supabase deployment.
- No real customer data, paid service, production migration, merge, or deployment is authorized by this checklist.

## Release gate

Do not describe the product as production-ready or a live SaaS service until:
1. All relevant CI workflows pass on the exact candidate commit.
2. All manual Android and desktop runtime QA cases are executed and defects triaged.
3. Data durability, recovery, accounting/GST behavior, accessibility, privacy and security are independently reviewed.
4. A separate explicit founder approval is obtained for any production backend, paid service, migration, merge or deployment.
