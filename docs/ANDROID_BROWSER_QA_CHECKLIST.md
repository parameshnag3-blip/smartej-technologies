# SMARTEJ TECHNOLOGIES — Android Browser QA Checklist

**Review date:** 2026-12-24  
**Target:** Android Chrome/mobile browser; responsive website and Business Suite/Admin Preview.  
**Status:** Test plan prepared; device execution not yet evidenced.  
**Budget:** ₹0. Use existing phone/browser only; no paid testing service or hosting.

## Safety before testing

- Use fictional sample values only.
- Do not enter passwords, OTPs, customer names, phone numbers, email addresses, invoices, tax IDs, bank details, or confidential business records.
- Do not connect a real database, payment service, messaging account, or external API.
- Do not click any control that would publish, delete, deploy, merge, or provision a service.

## Test matrix

| Area | Test | Expected result | Status |
|---|---|---|---|
| Load | Open V2 product page on Android Chrome | Loads without blank screen or fatal error | Not run |
| Load | Open admin preview | Prototype notice visible | Not run |
| Responsive | Portrait at narrow width | No page-wide horizontal overflow | Not run |
| Responsive | Landscape orientation | Content remains usable | Not run |
| Navigation | Tap each menu item | Correct section/page opens | Not run |
| Touch | Tap buttons and links | Controls are easy to target; no overlap | Not run |
| Forms | Submit empty required fields | Helpful validation; no crash | Not run |
| Numeric inputs | Try negative/large/decimal values | Invalid values rejected or handled safely | Not run |
| Tables | Scroll wide tables horizontally | Page remains stable; rows readable | Not run |
| Keyboard | Open Android keyboard in form | Focused field remains visible; layout usable | Not run |
| Keyboard | Use back/close keyboard | No accidental form submission or navigation | Not run |
| Refresh | Refresh after fictional local edits | Persistence behavior matches documented localStorage behavior | Not run |
| Storage | Clear browser site data | Clear warning that local-only records can be lost | Not run |
| Offline | Disable network after page load | Static page behavior is understood; no false sync claim | Not run |
| Accessibility | Use visible focus and labels | Fields and buttons are understandable | Not run |
| Accessibility | Increase browser text size | Main controls/content remain usable | Not run |
| Errors | Trigger empty state and invalid inputs | Clear feedback, no raw stack traces | Not run |
| Privacy | Inspect page copy | No invitation to enter real personal data in prototype | Not run |

## Business Suite-specific checks

- GST calculator: verify arithmetic with simple synthetic values; do not treat result as tax advice.
- Invoice: test rounding, quantity, price, tax, print preview, and duplicate invoice numbers.
- Stock: test zero/negative quantities, duplicate SKU, stock movement history.
- Income/expenses: verify totals and date/category validation.
- Reports: test CSV export and JSON backup/restore with synthetic data only; verify restore warning and replacement behavior.
- Profit Planner: test zero values, break-even, target sales, and edge cases.
- Business Assistant: confirm it is rule-based/offline and not represented as a live AI model.

## Admin Preview-specific checks

- Verify all 14 navigation areas listed in `ADMIN_DASHBOARD_MODULE_QA.md`.
- Test dashboard search and clear.
- Test sample-only forms and local state.
- Verify prototype warning remains visible.
- Confirm no live submission/network write is implied.

## Evidence record template

For each test, record:
- Date/time and browser version.
- Page URL/path and screen orientation.
- Test ID and synthetic input used.
- Expected versus actual result.
- Pass/fail/not-run.
- Screenshot only if it contains no personal or secret data.
- Defect severity and reproduction steps.

## Severity guide

- **Critical:** real data exposure, privilege bypass, destructive data loss, secrets exposed.
- **High:** core workflow broken, persistent incorrect financial calculation, mobile page unusable.
- **Medium:** feature partially works, confusing validation, significant layout/accessibility issue.
- **Low:** cosmetic issue with no workflow impact.

## Release gate

- [ ] All critical/high defects fixed and retested.
- [ ] Core Business Suite flows pass on Android Chrome.
- [ ] Admin preview navigation/forms pass with fictional data.
- [ ] Backup/restore behavior verified using synthetic records.
- [ ] No real-data, authentication, security, or production-readiness claims are made without evidence.
- [ ] Separate founder approval obtained before merge, production provisioning, API connection, or deployment.

**Current result:** Checklist is ready; actual Android device tests remain NOT RUN.
