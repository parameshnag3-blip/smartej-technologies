# SMARTEJ BUSINESS — Runtime QA Test Plan

**Prepared:** 2026-12-24  
**Target:** `v2/products.html` browser prototype  
**Execution status:** NOT EXECUTED. This document defines manual runtime tests; source inspection and CI do not replace these tests.  
**Environment:** Android Chrome and desktop Chrome; synthetic records only.

## Safety and test setup

- Use only fake names, phone numbers, emails, SKUs, invoice values and dates.
- Do not enter real customer, financial, tax, login or payment information.
- Use a disposable browser profile or clearable test storage. Export a backup before destructive restore tests.
- Do not connect a live backend, payment service or paid API. Do not merge or deploy as part of QA.
- Record device model, Android/Chrome versions, viewport, date, tester, result, screenshots (with synthetic data only), and reproducible steps for every failure.

## Entry checks

- [ ] Confirm the tested commit SHA and branch.
- [ ] Open the Business Suite page in a fresh browser profile.
- [ ] Confirm the prototype/localStorage warning is visible.
- [ ] Confirm no real account credentials or customer data are requested.
- [ ] Confirm browser storage is isolated from any personal/business records.

## Test cases

| ID | Area | Action | Expected result |
|---|---|---|---|
| BS-001 | First launch | Open page with empty localStorage; refresh | Dashboard loads without console-breaking errors; empty states are usable. |
| BS-002 | Persistence | Add a synthetic customer, refresh | Customer remains in this browser profile only. |
| BS-003 | Customer validation | Save blank name; save malformed email; save duplicate email with different letter case | Invalid values rejected; duplicate normalized email rejected; existing records unchanged. |
| BS-004 | Customer CRUD | Create, edit, delete a synthetic customer | Each action updates the visible list and survives refresh; cancellation preserves record. |
| BS-005 | Stock validation | Try blank name, negative quantity/cost/low-stock, non-numeric values | Invalid values rejected without changing stock. |
| BS-006 | Stock SKU uniqueness | Create SKU `QA-001`; attempt `qa-001` on another item | Duplicate SKU rejected case-insensitively. |
| BS-007 | Stock CRUD | Create item, edit quantity up/down, delete item | Stock totals and movement history update consistently; refresh preserves results. |
| BS-008 | Invoice validation | Try blank customer/item, invalid date, zero/negative quantity, negative price, GST above 100 | Invalid invoice is rejected; no income transaction is created. |
| BS-009 | Invoice create | Create invoice with synthetic customer/item/quantity/price/GST | Invoice saved and exactly one linked income record appears with matching total/date. |
| BS-010 | Invoice edit | Edit invoice amount/date/item | Same linked income record updates; no duplicate income row appears. |
| BS-011 | Invoice link protection | In disposable test data, remove/mis-type linked transaction or link two invoices to one transaction, then attempt edit | Edit is blocked safely; unrelated transaction remains unchanged. |
| BS-012 | Invoice delete | Delete invoice after confirmation; cancel a second delete | Confirmed delete removes invoice and its linked income; cancellation changes nothing. |
| BS-013 | Transaction protection | Attempt to edit/delete income linked to invoice | UI directs user to edit/delete invoice instead; linked records remain consistent. |
| BS-014 | Date boundaries | Test valid leap day, invalid leap day, month-end, impossible dates and malformed strings | Only genuine calendar dates accepted. |
| BS-015 | Numeric boundaries | Test empty, negative, decimal precision, very large values, NaN/Infinity-like text | Invalid/out-of-range values rejected; totals remain finite and sensible. |
| BS-016 | Backup export | Export JSON after creating synthetic customer, stock, invoice and transactions | Downloaded JSON parses and contains expected collections and records. |
| BS-017 | Valid restore | Export, change test records, restore exported file | Confirmation shown; restored records match backup. |
| BS-018 | Restore cancellation | Select valid backup and cancel confirmation | Current browser data remains unchanged. |
| BS-019 | Invalid restore | Try wrong app marker, malformed JSON, missing collection, oversized file (>5 MB) | Restore rejected; current records unchanged. |
| BS-020 | Duplicate restore | Use synthetic backup with duplicate IDs, invoice numbers, SKUs or customer emails (case-insensitive) | Restore rejected; current records unchanged. |
| BS-021 | Relationship restore | Use backup with missing/non-income/shared invoice transaction, mismatched amount/date, invalid movement stock ID | Restore rejected; current records unchanged. |
| BS-022 | Movement validation | Use duplicate movement IDs, missing stock ID, invalid date, NaN/Infinity change | Restore rejected. |
| BS-023 | Storage failure | In disposable profile, simulate storage unavailable/quota failure if safely possible | Clear error shown; in-memory state does not falsely report saved data. |
| BS-024 | CSV safety | Export values beginning with `=`, `+`, `-`, `@`, tabs and leading spaces | Spreadsheet formula prefixes are neutralized; normal values remain readable. |
| BS-025 | Print | Print invoice with popups allowed and blocked | Print view is readable; blocked popup produces clear recovery message. |
| BS-026 | Mobile layout | Test 320–360 px portrait, landscape, large text and keyboard open | No critical control is inaccessible; tables/forms do not hide actions. |
| BS-027 | Refresh/reopen | Refresh during normal use; close and reopen browser | No broken UI; persisted test data remains local to same profile. |
| BS-028 | Prototype boundaries | Inspect admin, contact, AI, payment and GST-related claims | No screen implies secure login, live cloud sync, live AI, payment processing or statutory GST filing where not implemented. |

## Release gate

A test is PASS only when its expected result is observed and recorded on the stated device/browser. Mark FAIL with reproduction steps and a synthetic screenshot; mark BLOCKED if the environment prevents execution. Do not mark unrun tests as passed.

Before any external pilot or production release:
1. All critical/high-risk runtime cases pass on supported Android and desktop browsers.
2. No open critical/high defect remains; medium/low defects are documented and accepted by the founder.
3. Security architecture, authentication, authorization, database/RLS, backup/restore, privacy and legal/accounting review are independently completed.
4. Prototype-only limitations are removed only after the corresponding real functionality is implemented and verified.
5. Founder separately approves any merge, deployment, paid service, production data, or customer pilot.

**Current release decision:** NOT READY for production/customer data. This plan is documentation only; it does not claim that runtime testing has occurred.
