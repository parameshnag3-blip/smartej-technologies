# SMARTEJ TECHNOLOGIES — Release Readiness & Next Phase

Last updated: 2026-12-21

This document separates work that can be completed in the static GitHub Pages repository from work that requires device access, external accounts, credentials, or a secure server.

## Current verified release

- Production site: https://parameshnag3-blip.github.io/smartej-technologies/
- Business Suite: https://parameshnag3-blip.github.io/smartej-technologies/v2/products.html
- Odia products: https://parameshnag3-blip.github.io/smartej-technologies/or/products.html
- Latest recorded release commit before this document: f5fc2092a4f2aa7f1025d101899c375331ca0d36
- Static checks and GitHub Pages deployment passed for that release.
- Automated checks are not a substitute for real Android browser testing.

## 1. Android/mobile manual QA — pending device owner test

The developer environment cannot interact with the owner's physical Android phone. Do not mark this as passed until the following checks are performed on a real phone.

Open the Business Suite link in Chrome on Android and test:

1. Page opens over HTTPS; refresh does not show a blank page.
2. Side navigation can be horizontally scrolled and every section opens.
3. GST calculator: enter 1000 and 18%; Add GST and GST included produce sensible results.
4. Invoice: create one test invoice, print/preview it, refresh, and confirm it remains saved.
5. Stock: add, edit, and delete a test item; check duplicate SKU validation.
6. Finance: add income and expense; confirm dashboard/report totals update.
7. Customers: add, edit, and delete a test customer; check duplicate email validation.
8. Backup: download JSON, change a test record, restore the backup, and verify the original record returns.
9. CSV export downloads and opens.
10. Rotate the phone and check that buttons, forms, and tables remain usable.
11. Check browser storage persistence after closing and reopening the tab.

Use only fictional test records. Do not enter real customer, financial, identity, or confidential business information. If a step fails, record the step number, what happened, and a screenshot with personal information hidden.

## 2. Language coverage — partial, full translation pending

The Business Suite currently has a language selector marked "limited translations". Most Business Suite labels and workflow content remain English. This is intentional disclosure, not complete localization.

Before calling localization complete:
- Translate all visible headings, buttons, labels, validation messages, empty states, reports, print output, backup/restore messages and help text.
- Verify Odia and Hindi first, then Bengali, Tamil, Telugu, Marathi and Gujarati.
- Ensure language switching updates the entire interface, not only one heading.
- Test long translated labels on narrow Android screens.
- Keep currency formatting and user-entered business data intact when switching languages.

Do not advertise the current selector as full eight-language support.

## 3. Secure accounts, backend and cloud backup — blocked on service setup

The current Business Suite uses browser localStorage. It has no user accounts, server database, cloud sync, password reset, or server-side authorization.

A real backend release requires:
- A project owned by the company in a backend provider (for example, Supabase or Firebase).
- Owner-controlled project URL and public client configuration.
- Server-side secrets stored only in provider environment variables; never commit service-role keys, private keys, or payment secrets to GitHub.
- Authentication with verified email/phone and secure recovery.
- Database tables and row-level access policies so each business can access only its own records.
- Server-side validation, rate limits, audit logs, backups and a documented restore procedure.
- Privacy policy and data-retention disclosures updated before collecting real customer data.
- Migration/export plan from existing browser-local records.

No live login or cloud storage should be claimed until a deployed backend and access-control tests pass.

## 4. Payment and Admin Dashboard — blocked on merchant and server credentials

A live payment flow must not be implemented using secret keys in browser JavaScript or a static GitHub Pages site.

Required before production payment:
- Merchant account and KYC completed with the chosen payment provider.
- Owner-created test/live API credentials.
- A secure backend endpoint to create payment orders.
- Signature verification on the server and webhook verification.
- Idempotency, duplicate-payment handling, refunds, failed-payment states and reconciliation.
- Admin roles protected by server-side authorization, not a hidden page or client-side password.
- Audit trail for admin actions and a least-privilege access model.
- Test-mode end-to-end verification before live mode.
- Legal, tax, privacy and payment-provider terms review.

Admin dashboard scope for first release:
- Admin sign-in with MFA where supported.
- User/business account list and status.
- Support/enquiry review.
- Payment/order status read-only view initially.
- Audit log and export.
- No ability to view users' passwords or unnecessary sensitive data.

## Safe release rule

Until sections 1–4 are genuinely tested and deployed, describe Business Suite as a free browser prototype with local-only storage. Do not collect real customer data, promise cloud backup, call the offline helper a live AI assistant, or accept real payments through the prototype.
