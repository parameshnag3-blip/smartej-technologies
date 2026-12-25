# SMARTEJ TECHNOLOGIES — consolidated release QA matrix

Status: preparation checklist only. No manual device/browser test is marked passed unless a tester records the date, device/browser, candidate URL/commit, and observed result. Use fictional data only.

## A. Eight-language homepage checks

Test each route independently on desktop and Android Chrome:

| Locale | Route | Source existence | Runtime check |
|---|---|---|---|
| English | `/` | Source found | NOT RUN |
| Hindi | `/hi/` | Source found | NOT RUN |
| Odia | `/or/` | Source found | NOT RUN |
| Bengali | `/bn/` | Source found | NOT RUN |
| Tamil | `/ta/` | Source found | NOT RUN |
| Telugu | `/te/` | Source found | NOT RUN |
| Marathi | `/mr/` | Source found | NOT RUN |
| Gujarati | `/gu/` | Source found | NOT RUN |

For each locale verify:
- Correct language text, `html lang`, page title, canonical URL, and no mixed-language hero/banner.
- Header logo/brand, Home, About, Services, Products, Contact navigation and footer links.
- Language selector lists all eight supported languages and routes to the correct equivalent page.
- Product cards are populated; SMARTEJ AI, SOFTWARE and BUSINESS descriptions are correct and do not imply unavailable live features.
- Contact form behavior is transparent: confirm whether it opens a mail client or submits to a backend; do not claim server delivery if none exists.
- Privacy and Terms links resolve.
- No broken local assets, console errors, horizontal overflow, clipped text, or overlapping sticky header.

## A2. Automated homepage locale source guard

The static workflow runs `scripts/check-homepage-locales.mjs` to verify all eight homepage route files, their expected `html lang` values, non-empty titles, canonical URLs, viewport metadata, and the presence of links to all eight locale destinations. This is source-level completeness evidence only; it does not validate translation quality, language-selector interaction, visual rendering, or mobile behavior.

## B. Responsive and accessibility checks

Record exact device/browser and viewport. Suggested widths: 360, 390, 768, 1024, and 1440 CSS pixels.

- Mobile menu opens, closes, and exposes all navigation links.
- Language selector is usable without horizontal scrolling.
- Buttons and links have usable touch targets and visible keyboard focus.
- Tab order is logical; skip link works; Escape closes any modal/menu where implemented.
- Reduced-motion preference is respected.
- Headings are hierarchical; form controls have labels; icon-only controls have accessible names.
- Check text contrast in rendered state; source colors alone are not a contrast pass.
- Test browser zoom at 200% without loss of content or functionality.

## C. Product and Business Suite demo checks

Use fictional sample data only:
- Product card links reach the correct page.
- GST calculator handles zero, decimal, and invalid/empty inputs with clear validation.
- Invoice creation, edit, delete, totals, and explicitly linked income record behavior are consistent.
- Stock adjustments and movement history reconcile.
- Income/expense totals and report exports match the synthetic fixture.
- JSON backup/restore handles valid, malformed, and oversized input safely.
- Clear browser storage and confirm the UI explains local-only storage and data-loss limitations.
- No production customer, tax filing, payment, or statutory accounting claim is made.

## D. Admin dashboard preview checks

The admin console is a browser-only preview, not a secure admin product. Never enter credentials or real customer data.

- Overview, Products/Catalogue, Billing, Enquiries, Customers, Operations, Support, Content, Team & Roles, Audit Log, Reports, and Quick Links load.
- Search, filters, navigation anchors, forms, and preview interactions behave as labeled.
- Role labels are clearly illustrative and do not imply server-enforced permissions.
- localStorage limits, input validation, CSV export bounds, and safe text rendering are tested with synthetic data.
- Keyboard-only navigation, focus order, screen-reader names, contrast, and mobile layout are manually checked.

## E. Security and release gates

- Current write RPC draft remains isolated from the full-app RLS workflow until its separate least-privilege owner and disposable PostgreSQL test harness are implemented and reviewed.
- Do not equate static guardrail success with RPC security validation.
- Confirm function ownership, role attributes, grants, RLS recursion behavior, transactional audit atomicity, stale-version checks, and concurrent transitions in disposable PostgreSQL only.
- Verify actual PostgREST exposed schemas and negative API access using the intended configuration.
- No live database, auth, payment gateway, AI model, or automated messaging is assumed.
- Verify backup/restore, privacy/retention decisions, independent security review, and incident handling before any real customer data.
- Check exact PR head SHA, relevant Actions runs, Pages deployment SHA, and deployed URL before release statements.
- Release decision remains HOLD while any critical/high gate is unverified.

## F. Evidence record template

For each manual test, record:
- Test ID and expected result
- Pass / Fail / Blocked / Not Run
- Date and timezone
- Device, OS, browser and version
- URL and exact Git commit SHA
- Synthetic test data used
- Screenshot or concise reproduction notes for failures
- Defect link and retest result

## Current disposition

Source files for eight homepage locales, privacy, terms, sitemap, static checker and shared JavaScript were retrieved during the source audit. These checks are not a runtime pass. All manual browser/Android QA remains NOT RUN until evidence is recorded. Do not merge or deploy based only on this checklist.

## Latest automated evidence — 2026-12-25

Candidate commit: `e8b3fabc283c3b6ec90216f41cf3e533559a8986` (PR #62 head at time of check).

GitHub Actions returned 10 completed workflow runs for this exact commit; all 10 concluded `success`:

- Static site checks (including HTML/local links, V1/V2 checks, Admin preview structure, Business Suite input/backup tests, selected disposable PostgreSQL checks).
- Full application SQL RLS disposable test.
- Full application projection RLS candidate.
- PostgREST API exposure negative test.
- SECURITY DEFINER owner verification and isolated RLS helper recursion pattern.
- Private projection owner candidate.
- Transactional projection sync candidate.
- RLS projection candidate test.
- Projection-backed RLS helper integration.
- Write RPC draft boundary guardrail.

This evidence applies only to the exact commit above and the synthetic/disposable test fixtures described by each workflow. It does not establish production security, live Supabase/PostgREST configuration, RPC write-function authorization/behavior, rendered browser correctness, or Android QA. The dedicated write-RPC workflow is a scope guardrail, not an RPC integration test. All manual browser/Android checks remain NOT RUN. Release remains HOLD; PR #62 remains draft and unmerged.

## Latest exact-head CI result — 2026-12-25

Commit: `8af13c991f768aa8edbf5d8064279f5104c2b115` (PR #62 current head at verification time).

All 10 GitHub Actions workflows for this exact commit completed successfully:
1. Static site checks.
2. Full application SQL RLS disposable test.
3. Full application projection RLS candidate.
4. PostgREST API exposure negative test.
5. SECURITY DEFINER owner verification / isolated helper-recursion check.
6. Private projection owner candidate.
7. Transactional projection sync candidate.
8. RLS projection candidate test.
9. Projection-backed RLS helper integration.
10. Write RPC draft boundary guardrail.

The run summaries and each job's step list were checked; every job concluded `success`. This remains CI evidence for synthetic/disposable fixtures only. The write-RPC job checks that the unapproved draft stays isolated; it does not validate the write RPC implementation. It does not replace live environment review, rendered browser testing, Android testing, or independent security review. Manual browser/Android cases remain NOT RUN. Release remains HOLD.


## New locale source guard — awaiting CI

The locale source guard and workflow integration were added on the feature branch. Latest relevant commits:
- Initial guard script: `cede55549103bb7d402d12d200a995b5c3bcde51`
- Workflow integration: `9850166fda925a4ac5ff6820c0e52ffb1dc16bf9`
- Regex correction: `50057383b2c9ca137790251323bf5ed6fc2a2ee0`
- Relative locale-link normalization: `edfd807b14463e4ed786eb1e628cf36687ef8939`
- QA matrix refresh: `60f537030c67db3a779ddf4271d355cb5171d623`

The guard was corrected to normalize relative locale links such as `./hi/` before checking the homepage's eight locale destinations. CI for the latest PR head has not yet been observed; do not mark this new check passed until the run completes. The guard verifies source metadata and that all eight locale destinations appear among the homepage source links; it does not verify that every localized page has a working selector or that translations are correct.


## Authoritative verification refresh — 2026-12-25

This section supersedes earlier candidate-head notes above where the recorded SHA differs from the current PR head. The PR metadata and Actions runs were rechecked against the exact current head commits.

| PR | Current head SHA | PR state | Exact-head Actions evidence | Decision |
|---|---|---|---|---|
| #62 | `48196dfcb9b0c7b7f72b4967e7ca15d069f8f360` | Open, Draft, unmerged; base `main` | 10/10 completed, all success | Automated checks pass; manual QA remains NOT RUN |
| #63 | `9ea0003e50541a9602d638f1907c465c19c9ecab` | Open, Draft, unmerged; base `main` | No Actions runs returned for this exact head | Do not infer a CI pass |
| #64 | `04fc00d172a8ec417f082dd4fd965c9ae1921395` | Open, non-draft, unmerged; base `main` | No Actions runs returned for this exact head | Do not infer a CI pass |
| #65 | `bfea968e5f87eeea46a155f27dae902bd454dc81` | Open, Draft, unmerged; base `main` | Not revalidated in this refresh | Proposed admin SQL remains unexecuted |
| #66 | `fc1dfa8b34642af06d829a9d626de597e92d30d8` | Open, Draft, unmerged; base PR #62 feature branch | 10/10 completed, all success | Documentation-only security review; not an independent audit |

### Current PR relationships and scope

- PR #62 is the consolidated admin-preview and validation candidate; it is still 291 commits ahead of `main` in the current compare result. Its breadth requires full diff review before any merge decision.
- PR #66 is based on PR #62's feature branch, not directly on `main`. It contains only the static security-review document and must not be mistaken for an independent production security sign-off.
- PR #63 and #64 are separate documentation branches, each two commits ahead of `main`. Their documents are complementary: Phase 1 hands-on preview QA versus broader production launch gates. Both are mergeable by GitHub's current metadata, but no merge is authorized.
- PR #65 is a 10-commit release candidate with six current changed paths in the compare result, including an unexecuted admin foundation migration. Its migration must remain unexecuted.

### Evidence boundary

The 10/10 results for #62 and #66 are GitHub Actions outcomes on the exact SHAs listed above. The workflows include synthetic/disposable security fixtures and source checks. They do not establish live production configuration, real customer-data safety, actual Android/browser rendering, translation quality, statutory GST/accounting compliance, or independent security review. AND-01 through AND-15 and admin browser runtime checks remain NOT RUN. Release remains HOLD.
