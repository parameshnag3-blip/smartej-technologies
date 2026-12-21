# Admin Dashboard Preview — Runtime Test Plan

**Target:** `v2/admin-preview.html` on branch `feature/admin-dashboard-consolidated-preview`  
**Purpose:** Manual browser verification of the static admin preview.  
**Status:** Test plan prepared; runtime tests have NOT yet been executed.

## 1. Test setup

- Open the preview HTML in a modern browser (Chrome or Edge recommended).
- Use a separate browser profile or clear only this preview's demo storage before a fresh test.
- Test once at desktop width and once at a narrow mobile width (approximately 360–390 CSS pixels).
- Use fictional values only. Never enter passwords, personal information, or real customer data.
- Keep the browser console open and record any errors.

## 2. Navigation and layout

- [ ] Every dashboard navigation item opens the correct section.
- [ ] Search finds matching dashboard items and shows a sensible empty state for no matches.
- [ ] Search clear control restores the unfiltered view.
- [ ] Keyboard shortcut for search works and does not interfere with typing in form fields.
- [ ] At mobile width, content remains readable; tables can be scrolled horizontally where needed.
- [ ] Keyboard Tab / Shift+Tab follows a logical order; focus remains visible.
- [ ] No horizontal page overflow beyond intended table containers.
- [ ] No console errors on initial load or navigation.

## 3. Product catalogue demo

- [ ] Add a fictional product with valid fields; it appears in the list.
- [ ] Submit with a blank name; submission is blocked and focus moves to the name field.
- [ ] Add a duplicate name; a clear validation message appears.
- [ ] Edit a product; only the intended record changes.
- [ ] Delete a product; the correct record is removed.
- [ ] Refresh the page; browser-local demo changes remain.
- [ ] Invalid or unavailable browser storage produces a visible message rather than a broken page.

## 4. Enquiry management demo

- [ ] Add an enquiry using fictional information.
- [ ] Change its stage and confirm the displayed status updates.
- [ ] Check each available filter/search path.
- [ ] Refresh and confirm local demo persistence.
- [ ] Confirm the interface does not imply that an enquiry was sent to or received from a real customer.

## 5. Support management demo

- [ ] Add a fictional support ticket.
- [ ] Change ticket status and priority.
- [ ] Verify list rendering and filters after changes.
- [ ] Refresh and confirm local demo persistence.
- [ ] Confirm no real support system or notification is triggered.

## 6. Content workflow demo

- [ ] Add a fictional content item.
- [ ] Edit title, language, stage, and revision fields where available.
- [ ] Confirm the revision value and stage display update correctly.
- [ ] Verify the demo transition sequence Draft → Review → Approved → Published → Draft, including edit-and-save at each stage.
- [ ] Refresh and confirm local demo persistence.
- [ ] Confirm no public website content is actually published.

## 7. Team and roles demo

- [ ] Add and edit a fictional roster entry.
- [ ] Change the displayed role.
- [ ] Confirm the roster updates and persists locally after refresh.
- [ ] Confirm role labels do not grant real permissions or create accounts.

## 8. Audit log demo

- [ ] Add a fictional event with valid fields.
- [ ] Confirm the event appears in the demo log.
- [ ] Check that invalid required fields are rejected.
- [ ] Refresh and confirm local demo persistence.
- [ ] Confirm the UI clearly describes this as a local, editable demo log—not a secure or tamper-proof audit trail.

## 9. Reports and CSV export

- [ ] Refresh report counts and confirm they reflect the browser-local demo records.
- [ ] Export the CSV and confirm it downloads.
- [ ] Open the CSV and verify headers, counts, and status totals.
- [ ] Confirm the export contains aggregate counts only, not personal or customer record details.
- [ ] Confirm the temporary download URL is released and no console error occurs.

## 10. Resilience checks

- [ ] With a backup of the demo data, deliberately corrupt one demo storage value and reload; the page should recover with sample data or a clear message.
- [ ] Simulate storage being unavailable (for example, a restrictive/private browser context) and verify the page remains usable with an explanatory message.
- [ ] Test repeated rapid submissions/clicks for duplicate or inconsistent records.
- [ ] Reload after changes and verify there is no cross-module data corruption.

## 11. Release boundary

Passing this checklist only verifies the browser preview. It does not establish production readiness. Before real operational use, the product still needs a secure backend, real authentication, server-side authorization, database persistence, protected audit records, backups and restore tests, privacy/security review, and deployment controls. GitHub Pages and browser localStorage are not a secure admin platform.

## 12. Test record

| Field | Record |
| --- | --- |
| Tester | |
| Date | |
| Browser / version | |
| Device / viewport | |
| Console errors | |
| Passed tests | |
| Failed tests and reproduction steps | |
| Retest result | |

**Current result:** Not run. This document is a prepared manual test plan, not evidence of completed runtime testing.


## 13. Repeatable browser test procedure

Run these checks against the preview branch in a non-production browser profile. Record each result as **Pass / Fail / Not tested**; attach a screenshot or concise reproduction note for every failure. Do not use real names, phone numbers, email addresses, passwords, or customer records.

### A. Fresh-profile and storage baseline
1. Open browser developer tools → Application/Storage → Local Storage for the preview origin.
2. Before the first run, confirm the six demo keys below are absent or clear only these exact keys.
3. Reload the page and confirm the sample rows/metrics render without console errors.
4. Add one fictional record in each module, reload, and confirm that record remains on the same browser profile.
5. Do not expect records to sync to another browser, device, or user.

Exact browser-local demo keys:
- Product catalogue: `smartej_admin_product_demo_v1`
- Enquiries: `smartej_admin_enquiry_demo_v1`
- Support: `smartej_admin_support_demo_v1`
- Content: `smartej_admin_content_demo_v1`
- Team roster: `smartej_admin_team_demo_v1`
- Audit preview: `smartej_admin_audit_demo_v1`

### B. Search, navigation and keyboard
1. Search for a visible unique word from a dashboard card; confirm matching sections/records remain visible.
2. Search for a string that does not exist; confirm the empty-state message appears.
3. Activate Clear search; confirm the normal dashboard returns.
4. Press Ctrl+K (or Cmd+K on macOS); confirm focus moves to dashboard search.
5. Type in a form field and press the shortcut; confirm the form value is not lost.
6. Focus the search field and press Escape; confirm search clears and focus leaves the field.
7. Use Tab and Shift+Tab through navigation, search, form controls and row actions; confirm the focus indicator is visible and order is sensible.
8. Use browser Back and Forward after changing section hashes; confirm the active navigation indicator follows the current section.

### C. Form validation and data integrity
For each of the six modules, test one valid fictional entry, one blank required field, and one duplicate where duplicate checking is supported. Confirm feedback is understandable, the correct row changes, and no unrelated row is changed.
- Product: add, edit, duplicate, delete; verify counts after each action.
- Enquiry: add and change stage; verify stage filters and report totals.
- Support: add ticket and change status/priority; verify filters and report totals.
- Content: add, edit, and walk the item through the available workflow stages; confirm revision increments only when edited.
- Team: add, change role, reject an unknown role, and remove a demo entry; confirm labels do not create real accounts or permissions.
- Audit: add a valid event; confirm newest event appears first and the list never exceeds 200 entries.

### D. Malformed and unavailable storage
Use only a disposable test profile and restore the original state after the test.
1. Back up the value of one demo key.
2. Replace that key's value with invalid JSON such as `{` and reload.
3. Confirm the page does not crash; it should show sample data or a readable recovery message.
4. Restore or clear only that test key and reload.
5. If practical, test in a browser context where storage is blocked/full; confirm a visible warning appears and the page remains usable.
6. Never paste production/customer information into Local Storage.

### E. Responsive and export checks
1. Test at approximately 390px and 360px viewport widths; repeat on an actual Android phone.
2. Confirm navigation can be horizontally scrolled, page content does not overflow horizontally, and each table can be scrolled within its own wrapper.
3. Rotate the phone if available; confirm controls remain reachable.
4. Export the report CSV; open it in a spreadsheet or text editor and confirm it contains only aggregate metrics and status counts.
5. Confirm no personal/demo row details appear in the CSV and no console error occurs.

## 14. Execution evidence template

| Test ID | Area | Result (Pass / Fail / Not tested) | Browser/device | Evidence or reproduction notes |
| --- | --- | --- | --- | --- |
| A1–A5 | Fresh profile / storage | | | |
| B1–B8 | Search / navigation / keyboard | | | |
| C1 | Product catalogue | | | |
| C2 | Enquiries | | | |
| C3 | Support | | | |
| C4 | Content workflow | | | |
| C5 | Team roster | | | |
| C6 | Audit preview / 200-event cap | | | |
| D1–D6 | Storage resilience | | | |
| E1–E5 | Mobile / CSV export | | | |

**Important:** No results are pre-filled. A test is passed only after a person actually performs it in a browser and records evidence. Source-level checks do not count as runtime execution.
