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
