# Admin Dashboard Preview — QA Checklist

**Scope:** browser-only prototype in `v2/admin-preview.html`. This checklist validates the demo interface, not production security or backend behavior.

## Before testing
- Open the preview on a current desktop or mobile browser.
- Use only the fictional sample records already shown.
- Do not enter passwords, personal information, customer details, API keys or payment data.
- Treat browser-local changes as disposable; clearing site data may remove them.

## Navigation and layout
- [ ] Each sidebar item opens the matching section.
- [ ] Active navigation state follows the selected section.
- [ ] Dashboard search finds relevant visible sample records and handles no-match results.
- [ ] Keyboard shortcut for search works where supported.
- [ ] At a narrow mobile width, content remains readable and tables can scroll horizontally.
- [ ] Buttons and form controls remain reachable without overlapping the page.

## Module checks
- [ ] Product catalogue: add/edit/search/filter sample products and confirm the displayed state updates.
- [ ] Enquiries: add or update a sample enquiry, change its status, and confirm the list and counts update.
- [ ] Support: update a sample ticket and confirm the visible status/priority.
- [ ] Content workflow: create or update a sample content item and move it through available demo stages.
- [ ] Team & roles: inspect role labels and confirm the page clearly treats them as illustrative only.
- [ ] Audit log: confirm demo actions appear as expected and the page does not describe the log as tamper-proof.
- [ ] Reports: verify displayed totals are clearly marked as sample/demo values.
- [ ] CSV export: download the aggregate report and open it to confirm headers and rows are readable.

## Data and safety checks
- [ ] Refresh the page and note which demo changes persist in this browser.
- [ ] Confirm the page clearly warns that localStorage is browser-local and not secure storage.
- [ ] Confirm there is no claim of real authentication, server-side authorization, database access or live analytics.
- [ ] Confirm no real personal/customer data is needed for any test.

## Release boundary
Passing this checklist means only that the static preview behaves as expected in the tested browser. It does **not** approve production use.

A production admin release remains blocked until managed authentication, server/database-enforced authorization, protected data storage, audit logging, backup/restore testing, privacy review and security testing are implemented and verified. GitHub Pages alone cannot provide these controls.

## Test record
Record the date, browser/device, viewport, checklist failures and screenshots of non-sensitive UI issues. Do not attach screenshots containing personal data or credentials.

## Automated source checks (latest review)
- [x] 89 HTML IDs inspected; no duplicate IDs found in the latest source pass.
- [x] 14 in-page navigation links inspected; no missing anchor targets found in the latest source pass.
- [x] All 10 inline JavaScript blocks passed a JavaScript syntax compilation check in the latest source pass.
- [x] Responsive CSS breakpoints for tablet/mobile widths and horizontal table overflow are present.
- [x] Prototype warning is present in the page.

**Not yet verified:** real browser interaction, visual layout on physical devices, keyboard/screen-reader usability, and runtime behavior of every form/export. These require browser/device testing and must not be inferred from source checks alone.

## Accessibility source review
- [x] One primary `<main>` landmark, one `<nav>` landmark and a page `<header>` are present.
- [x] Visible form labels are present for the form controls in the source.
- [x] Search input has an explicit accessible name; the clear-search button has an `aria-label`.
- [x] A `:focus-visible` style is present.
- [ ] Keyboard-only navigation and focus order still require a real browser test.
- [ ] Screen-reader announcements and contrast still require assistive-technology/visual testing.

## JavaScript source review
- [x] All 8 inline JavaScript blocks passed syntax compilation during source QA.
- [x] All 8 demo forms have submit handlers in their corresponding JavaScript modules; the automated source checker now asserts this. No inline HTML event-handler attributes were found.
- [x] Demo records are rendered with DOM nodes and `textContent`; no `innerHTML` assignment was found in the scripts.
- [x] Demo storage reads are guarded against malformed JSON/storage errors in the individual modules.
- [x] Product, enquiry, support, content, team and audit demo data use browser-local storage only.
- [x] CSV export builds aggregate counts and revokes its temporary object URL after download.
- [ ] Runtime checks for create/edit/delete, corrupted storage, storage quota errors, and CSV download still require browser execution.
- [ ] This source review does not establish security, real authentication, server persistence, or production readiness.



## Content workflow source review (latest update)
- [x] Content stage selector includes Draft, Review, Approved and Published for editing.
- [x] Editing an existing item preserves its current workflow stage.
- [x] Demo stage action now follows Draft → Review → Approved → Published → Draft.
- [ ] Manual browser interaction and persistence checks for each transition remain unexecuted.


## Product, enquiry, support and team source review (latest pass)
- [x] Product demo uses textContent for product names and validates duplicate names before adding or editing.
- [x] Product edit, cancel-edit and delete actions are wired to the browser-only demo state.
- [x] Enquiry stage options are constrained to the defined demo stages; new references are generated from existing ENQ numeric IDs.
- [x] Support status options are constrained to the defined demo statuses; new ticket references are generated from existing SUP numeric IDs.
- [x] Team role changes are checked against the defined illustrative role list before saving.
- [x] All eight inline JavaScript blocks still pass syntax compilation; no duplicate HTML IDs or broken in-page anchors were found in this source pass.
- [ ] Browser interaction, storage-failure behavior and repeated rapid submissions remain untested at runtime.


## Color contrast source review (latest pass)
- [x] Reviewed the declared CSS text/background color pairs for the primary muted text, navigation, and status badges.
- [x] Found the original muted text token (#6b7890) below WCAG AA's 4.5:1 normal-text target on both the white panel (4.45:1) and page background (#f3f6fb, 4.11:1).
- [x] Updated the shared muted text token to #5d6b80; calculated contrast is approximately 5.41:1 on white and 5.00:1 on the page background.
- [x] The sampled navigation and status text/background pairs reviewed in source were at or above 4.5:1.
- [ ] Full rendered-page contrast, hover/disabled states, gradients, icons and all component combinations still require visual/accessibility testing in a browser. These source calculations do not certify complete WCAG conformance.


## Keyboard focus source review (latest pass)
- [x] Expanded the CSS `:focus-visible` indicator from selected form controls to all focusable elements, including navigation links and dashboard search controls.
- [x] Retained a clearly visible 3px outline with offset for keyboard focus.
- [ ] Actual Tab/Shift+Tab focus order, focus visibility against every component state, and keyboard operation still require browser testing.


## Search, navigation and mobile layout source review (latest pass)
- [x] All 12 sidebar links point to existing in-page targets.
- [x] Search input has an accessible name; clear-search control has an accessible label and resets the query.
- [x] Ctrl/Cmd+K focuses search; Escape clears and blurs it when search is focused.
- [x] Search filters visible dashboard cards/panels and navigation links using textContent; no HTML injection is used.
- [x] Mobile navigation is horizontally scrollable and keeps link labels on one line.
- [x] Data tables use a horizontal-scroll wrapper to preserve narrow-screen readability.
- [x] Updated the mobile header to wrap its title and search row and let the search field use available width on screens at or below 700px.
- [ ] Actual mobile viewport rendering, touch scrolling, browser back/forward navigation state and keyboard interaction still require runtime testing.

- [x] Active sidebar navigation now sets `aria-current="location"` and follows URL hash changes, including browser back/forward navigation at source level.
- [ ] Verify active-link announcement with a screen reader and test browser back/forward behavior in a real browser.


## Form validation and local-data handling source review (latest pass)
- [x] Six demo forms use required text inputs, trimming, and duplicate-name/summary checks where applicable.
- [x] User-entered values are rendered through DOM text nodes/textContent rather than HTML string injection.
- [x] Select values and stored records are checked against each module's allowed demo values when loading localStorage.
- [x] Storage reads/writes are guarded; the UI explains that saved demo changes are local to this browser/device and may not persist if storage is unavailable.
- [x] Added a 200-event cap to the browser-only audit preview list to limit unbounded local growth.
- [x] Form fields have explicit maxlength limits; no real personal or customer data should be entered.
- [ ] Browser runtime tests for empty input, duplicate input, invalid/tampered select values, malformed localStorage, quota errors, reload persistence and the 200-event cap are not yet executed.
- [ ] This browser-only audit preview is not a secure, immutable or server-side audit trail.


## Production backend planning
- [x] Added `docs/ADMIN_BACKEND_SECURITY_REQUIREMENTS.md` defining the proposed architecture, role boundaries, authentication, server-side authorization, data model, API requirements, audit, privacy, backup, incident response and production release gates.
- [ ] Backend, database, identity provider and hosting are not implemented or selected. No paid services are approved; continue with fictional data and ₹0 prototype work only.


## Database and API planning (documentation only)
- [x] Added `docs/ADMIN_DATABASE_SCHEMA.md` with proposed entities, relationships, ownership scope, indexes, privacy/retention and migration principles.
- [x] Added `docs/ADMIN_API_CONTRACT.md` with illustrative route families, role/permission matrix, request/response conventions, validation, pagination, rate limits, audit and testing requirements.
- [ ] No database, API server, authentication, authorization service or production integration has been implemented.
- [ ] Schema, role matrix, data inventory, privacy/retention rules, vendors and recurring costs require Founder review before backend implementation.
- [ ] Continue to use fictional sample data only; no paid services are approved.


## Backend implementation roadmap (planning only)
- [x] Added `docs/ADMIN_BACKEND_IMPLEMENTATION_ROADMAP.md` with phase gates, module sequence, definition of done, ₹0 work boundaries and current blockers.
- [ ] First production module, roles, data purpose/retention and technical vendor remain subject to Founder approval.
- [ ] No backend, database, identity provider or production API has been implemented by this roadmap.
## Enquiry management requirements (planning only)
- [x] Added docs/ENQUIRY_MANAGEMENT_REQUIREMENTS.md defining actors, data minimization, workflow transitions, record-level access, illustrative API behavior, audit, privacy, synthetic tests, acceptance criteria and release blockers.
- [ ] Requirements are conceptual only; no enquiry backend, database, authentication or API has been implemented.
- [ ] Founder review and privacy/security/cost approval are required before production implementation.
- [ ] Continue using fictional data only; ₹0 prototype/documentation work only and no paid service is approved.
## Enquiry database and security test planning (documentation only)
- [x] Added docs/ENQUIRY_DATABASE_DESIGN.md covering logical entities, relationships, constraints, indexes, privacy, concurrency, team isolation, migrations and backups.
- [x] Added docs/ENQUIRY_SECURITY_TEST_SPEC.md covering authentication, negative authorization, validation, workflow integrity, privacy, abuse resistance, audit and release gates.
- [ ] These are conceptual plans only; no database/backend/security controls are implemented and no security tests have been executed.
- [ ] Founder approval, privacy/security review, vendor/data-location decision and explicit cost approval remain release blockers.
- [ ] Continue with synthetic data and ₹0 planning/prototype work only.

## Consolidated source review — 2026-12-21
- [x] Re-fetched the current dashboard source from the active draft branch.
- [x] All 8 inline JavaScript blocks compile with the JavaScript Function parser (source syntax check only).
- [x] 6 submit-event handlers are present for the six demo forms.
- [x] No direct `.innerHTML =` assignments found in the page source; visible dynamic text uses text nodes/`.textContent`.
- [x] 64 element IDs checked; no duplicates.
- [x] 12 in-page navigation links checked; all targets exist.
- [x] Prototype-only warning and fictional-data safeguards are present.
- [x] Browser-local storage usage is present and is explicitly not a secure database.

- [x] Expanded `docs/ADMIN_PREVIEW_RUNTIME_TEST_PLAN.md` with exact six localStorage demo keys, reproducible search/keyboard/navigation cases, form/data integrity checks, malformed/unavailable storage recovery, mobile/CSV checks, and an evidence matrix.

**Still pending:** no real browser or Android-device session was available for this review. Do not mark manual interaction, touch layout, keyboard sequence, storage quota/error handling, malformed-storage recovery, CSV file opening, or screen-reader checks as passed. Execute the manual runtime plan before treating Phase 3 as complete.


## Repeatable source check
From the repository root, run:

```sh
node scripts/check-admin-preview.mjs
```

This dependency-free script checks unique IDs, in-page anchor targets, inline JavaScript syntax compilation, required demo forms, absence of direct `.innerHTML =` assignments, prototype/sensitive-data warnings, declared document language and viewport, landmark counts, accessible search controls, visible keyboard-focus styling, and the scrollable table wrapper. These are source-level assertions only; they do not prove full WCAG conformance, execute the page, or replace manual desktop/Android browser testing, accessibility review, or security testing.


## Browser-local stored data bounds — latest source pass
- [x] Product, enquiry, support, content and team demo storage now rejects saved arrays over 500 records.
- [x] Audit preview storage rejects saved arrays over 200 events.
- [x] Stored text fields and identifiers are length-bounded during load validation; content revision values are bounded to a positive integer range.
- [x] These checks limit accidental or tampered browser-local demo payloads before rendering; they are not a security boundary and do not protect against a user who controls their browser.
- [ ] Runtime tests for oversized arrays, oversized fields, invalid record shapes and fallback-to-seed behavior remain pending. No browser/device runtime test was executed in this source pass.

## Submission caps and report input handling — latest source pass
- [x] Product, enquiry, support and team creation handlers stop new records when the browser-local list reaches 500 entries; editing existing products remains available at the cap.
- [x] Reports reader ignores non-array values and arrays larger than 500 entries rather than reporting an oversized raw count.
- [x] Existing load-time field/enum validation remains in place for each module; audit preview retains its separate 200-event cap.
- [ ] Verify the 500-record boundary and one-over-limit rejection in a real browser for all four create forms.
- [ ] Verify report counts with missing, malformed and oversized localStorage values in a real browser.
- [ ] These client-side limits are usability/resource safeguards only. Browser storage remains user-controlled and is not a security boundary, database, or backup.


## Latest consolidated source pass (2026-12-27)
- [x] 89 unique HTML IDs and 14 in-page links were inspected; no duplicate IDs or missing anchor targets were found.
- [x] All 10 inline JavaScript blocks compiled successfully during the source inspection.
- [x] Confirmed submit handlers exist for support, content, enquiry, product, team, audit, customer and billing forms.
- [x] Confirmed separate browser-local storage keys are used by the eight data modules; these are not shared or server-backed.
- [x] Exercised the three CSV cell-sanitizing helpers with formula-leading values (=, +, -, @, tab and carriage return), ordinary text and embedded quotes; expected neutralization/quoting output was produced.
- [ ] No real browser/device session was available for this pass. Form submissions, edit/delete actions, refresh persistence, downloads, mobile layout and accessibility remain runtime-unverified.
