# SMARTEJ BUSINESS — Android QA Readiness & Release Blocker Audit

**Prepared:** 2026-12-24  
**Target:** Static browser prototype at `v2/products.html`  
**Status:** Preparation only. No device runtime test was executed while preparing this document.

## 1. Android test protocol

Use Android Chrome with a fresh/disposable browser profile and synthetic data only. Do not use real customer names, phone numbers, email addresses, invoices, tax records, passwords, API keys, or payment details.

Before testing, record:
- Device model and Android version
- Chrome version
- Screen size / display scaling
- Candidate branch and exact commit SHA
- Test date and tester
- Whether browser storage is isolated and disposable

### Test sequence

| ID | Test | Steps | Expected result | Status |
|---|---|---|---|---|
| AND-01 | First open | Open the Business Suite URL in a fresh profile | Page loads; prototype/localStorage limitation is visible | NOT RUN |
| AND-02 | Narrow layout | Test portrait at the narrowest available viewport | No critical action or navigation is clipped | NOT RUN |
| AND-03 | Landscape | Rotate device while on dashboard and forms | Layout remains usable; no inaccessible controls | NOT RUN |
| AND-04 | Keyboard | Focus each text, number, date and email field | Keyboard does not permanently cover submit/cancel controls | NOT RUN |
| AND-05 | Customer | Add, edit, cancel and delete a synthetic customer; refresh | Validation and local persistence behave as specified | NOT RUN |
| AND-06 | Stock | Add/edit item; test duplicate SKU and invalid numeric values | Invalid input rejected; stock/movement display remains consistent | NOT RUN |
| AND-07 | Invoice | Create, edit, cancel and delete a synthetic invoice | Exactly one linked income record; values and dates remain consistent | NOT RUN |
| AND-08 | Transaction protection | Attempt to edit/delete invoice-linked income | Direct change is blocked or safely redirected to invoice action | NOT RUN |
| AND-09 | GST | Test valid, blank, negative, over-100% and very large values | Invalid inputs show a clear error; valid calculation remains correct | NOT RUN |
| AND-10 | Backup | Export, restore, cancel restore, and reject malformed backup | Current data remains unchanged after cancellation or invalid restore | NOT RUN |
| AND-11 | Refresh/reopen | Refresh and reopen same browser profile | Synthetic records persist only in that browser profile | NOT RUN |
| AND-12 | Print | Preview invoice print; test popup blocked if possible | Readable print layout or clear recovery guidance | NOT RUN |
| AND-13 | CSV | Export synthetic values beginning with formula characters | Spreadsheet formula prefixes are neutralized | NOT RUN |
| AND-14 | Storage boundary | Clear only disposable test-site storage after backup | Data-loss warning/limitation is understood; no claim of cloud backup | NOT RUN |
| AND-15 | Prototype claims | Inspect dashboard, admin and contact flows | No misleading claim of secure login, cloud sync, live AI, payments or GST filing | NOT RUN |

For every case, record PASS only after observing the expected result. Record FAIL with reproducible steps and a screenshot containing synthetic data only. Use BLOCKED if the device/browser cannot perform the test. Never convert NOT RUN into PASS based on source inspection or CI.

## 2. Current release blocker audit

| ID | Blocker | Severity | Evidence / required closure |
|---|---|---|---|
| RB-01 | Browser localStorage is not a secure cloud database or backup | HIGH | Keep local-only prototype warning; design and independently review durable storage/recovery before production |
| RB-02 | Admin roles and audit entries are browser-side demonstrations | CRITICAL | Implement server-side authentication, authorization and tamper-resistant audit only after separate approval |
| RB-03 | SECURITY DEFINER function owner and effective privileges not fully proven | CRITICAL | Resolve all five findings in `SECURITY_DEFINER_EFFECTIVE_PRIVILEGE_REVIEW.md` in a disposable environment |
| RB-04 | RLS helper recursion/behavior not proven against the complete intended policy set | CRITICAL | Full-schema synthetic PostgreSQL tests; do not use broad BYPASSRLS as a shortcut |
| RB-05 | Actual PostgREST exposed-schema configuration not verified | CRITICAL | Verify target configuration and all anonymous/authenticated negative RPC paths before any API connection |
| RB-06 | Automated validation passed for exact candidate `8af13c991f768aa8edbf5d8064279f5104c2b115` (10/10 workflows); manual/device coverage remains incomplete | HIGH | Retain exact-head CI evidence; complete real Android/desktop runtime QA and investigate any regression |
| RB-07 | Android and desktop runtime QA not executed | HIGH | Complete runtime QA plans on supported browsers and retain evidence |
| RB-08 | Accounting/GST outputs are not certified accounting or statutory GST filing | HIGH | Independent accounting/tax review; keep claims limited to calculator/record-summary functionality |
| RB-09 | No production backend, payment gateway, live AI model or automatic messaging | HIGH | Do not market these as live features; separate approval and implementation required |
| RB-10 | No independent privacy/security review or external pilot approval | HIGH | Complete review, defect triage, and obtain explicit founder approval |

## 3. Release decision

**Current decision: NOT READY for production release or external customer-data use.**

The current deliverable remains a static browser prototype using localStorage and synthetic/sample data. Source-level validation and isolated CI fixtures do not establish Android runtime correctness or production security.

A limited demonstration may use fictional data only, with the prototype limitations stated clearly. Do not enter real customer or financial records.

## 4. Scope and approval boundaries

- ₹0 budget: no paid API, hosting, subscription, database, or service activation.
- No production database, real data, production migration, merge, or deployment as part of this audit.
- This document does not approve production security, legal compliance, statutory GST, or accounting correctness.
- Any production provisioning, paid service, migration, merge, or deployment requires separate explicit founder approval.


## CI evidence refresh — 2026-12-24

The 69 Business Suite validation scenarios (GST, stock, backup/restore, customer, invoice, and income/expense transaction suites) were included in the successful static validation workflow for code candidate commit `9d75b6ea53a019e54e0104e2df0fbb591bd048d5` (run `51628991418`). The following isolated security checks on that same candidate also completed successfully:

- Disposable PostgreSQL RLS projection candidate: `51628984443` and `51628991598`.
- SECURITY DEFINER owner verification: `51628991467`.
- Disposable PostgREST negative-route test: `51628991516`.

**Scope:** These are CI checks against the candidate commit and synthetic fixtures. Later commits `aeef4456dcc517b15b603ce522db9701f2fd1d7b` and `b00d792952ba86c525d195e5c76a5d1e6e48600d` only update security-evidence documentation; no workflow runs were returned for those documentation-only commits. This evidence does not establish Android/desktop runtime QA, full-schema security, actual Supabase configuration, or production readiness. RB-07 and the production blockers remain open.


## CI evidence refresh — 2026-12-25

For PR #62 candidate commit `8af13c991f768aa8edbf5d8064279f5104c2b115`, all 10 associated GitHub Actions workflow jobs completed with conclusion `success`. This included static site checks, Business Suite validation suites, disposable PostgreSQL RLS/projection tests, PostgREST negative exposure tests, isolated owner checks, and the write-RPC draft-boundary guardrail.

This updates only the automated-evidence status. It does not change any AND-01 through AND-15 result: all physical-device Android cases remain `NOT RUN` because no real Android browser session was performed. It also does not establish live production security or authorize a merge, deployment, production database, paid service, or real-data use.


## Latest branch status — 2026-12-25

PR #62 head at this refresh: `60f537030c67db3a779ddf4271d355cb5171d623`. Ten associated GitHub Actions workflows were observed in `queued` state, including the static site workflow that now invokes the eight-locale source guard. No result is recorded as passed until those runs complete.

The locale guard was added in `cede55549103bb7d402d12d200a995b5c3bcde51`, connected to the static workflow in `9850166fda925a4ac5ff6820c0e52ffb1dc16bf9`, and its regex handling was corrected in `50057383b2c9ca137790251323bf5ed6fc2a2ee0`. The QA matrix documentation was normalized in `60f537030c67db3a779ddf4271d355cb5171d623`.

**Manual test status is unchanged:** AND-01 through AND-15 remain NOT RUN. This requires an actual Android Chrome session and cannot be truthfully completed by source inspection or GitHub CI. PR #62 remains draft and unmerged; production release remains on HOLD.
