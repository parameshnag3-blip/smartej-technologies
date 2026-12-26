# SMARTEJ TECHNOLOGIES — Release PR Consolidation Plan
Date: 2026-12-24
Target: 2027-01-01
Repository: parameshnag3-blip/smartej-technologies

## Purpose
This document records a safe, evidence-based triage plan for the currently open pull requests. It is a planning artifact only. It does not merge PRs, deploy the site, provision services, or authorize paid usage.

## Verified repository state (2026-12-24)
- 24 open pull requests were returned by the GitHub API.
- `main` is the base branch for all 24 open PRs.
- `release-2027-01-01` is 8 commits ahead of `main`, 0 commits behind at the time checked (comparison performed 2026-12-24).
- The release branch comparison currently shows 6 changed paths: `docs/ADMIN_INVITATION_AND_FOUNDER_BOOTSTRAP.md`, `docs/RELEASE_PR_CONSOLIDATION_PLAN.md`, `docs/DATABASE_SECURITY_REMEDIATION_CHECKLIST.md`, `scripts/check_v1_homepage.py`, `supabase/migrations/202612240001_admin_foundation.sql`, and `v2/products.html`.
- The GitHub API returned 24 open PRs in this audit; all are still open and none was merged as part of this review.
- PR #65 has 5 changed files. Its `Static site checks` workflow completed successfully; this is automated validation only, not Android/browser QA or database security validation.
- PR #62's `Static site checks` workflow also completed successfully. Its 32-file scope remains a mixed preview/documentation/SQL draft and needs separate review.
- PR #63 and #64 are related but distinct checklist documents (`PHASE1_RELEASE_READINESS.md` and `PRODUCTION_LAUNCH_READINESS.md`); compare content before selecting a canonical checklist.
- PR #65 is a draft release PR. It is not merged. No deployment or production release is confirmed by this audit.
- A successful static check is not a substitute for Android device QA, accessibility review, security review, or production service validation.

## Open PR inventory and triage

| PR | Scope | Triage | Release handling |
|---|---|---|---|
| #65 | Release branch; Business Suite data-safety changes | Release candidate | Keep draft until release gates pass. Review full diff and run checks. |
| #64 | Production launch readiness checklist | Documentation | Compare with #63 and consolidate duplicate checklist content; keep one canonical checklist. |
| #63 | Phase 1 release readiness checklist | Documentation | Compare with #64; do not merge both blindly. |
| #62 | Admin preview consolidation, admin/enquiry backend drafts, SQL/RLS fixtures and checks | Mixed code + draft backend/security docs | Highest-risk PR. Review SQL, tests and browser-only UI separately; do not treat draft SQL as deployed backend. |
| #61 | Browser-only Reports & Analytics demo | Admin UI | Same `v2/admin-preview.html` file family as #54–#60; review as a sequence/combined final state, not independent isolated merges. |
| #60 | Browser-only Audit Log demo | Admin UI | Same-file overlap; consolidate with #54–#61. |
| #59 | Browser-only Team & Roles demo | Admin UI | Same-file overlap; consolidate with #54–#61. |
| #58 | Browser-only Content Management demo | Admin UI | Same-file overlap; consolidate with #54–#61. |
| #57 | Browser-only Support Management demo | Admin UI | Same-file overlap; consolidate with #54–#61. |
| #56 | Browser-only Enquiry Management demo | Admin UI | Same-file overlap; consolidate with #54–#61. |
| #55 | Browser-only Product Catalogue demo | Admin UI | Same-file overlap; consolidate with #54–#61. |
| #54 | Interactive Admin Dashboard preview | Admin UI | Same-file overlap; consolidate with #54–#61. |
| #53 | SMARTEJ AI zero-cost mobile demo prototype shell | Prototype | Separate product prototype; static demo only, not live AI. Requires Android/manual QA. |
| #52 | SMARTEJ AI mobile-first prototype plan | Documentation | Keep as product planning reference; not a release blocker for public site. |
| #51 | SMARTEJ AI 90-prompt language evaluation set | Research | Keep as test asset; review quality before relying on its scores. |
| #50 | SMARTEJ AI zero-budget provider evaluation | Research | Revalidate pricing/terms before any provider integration. |
| #49 | SMARTEJ AI UI/UX specification | Product design | Planning artifact; do not represent as implemented features. |
| #48 | SMARTEJ AI product vision and MVP requirements | Product requirements | Planning artifact; separate from the January public-site release. |
| #47 | Admin API implementation/security test plan | Documentation | Merge only after consistency review with #42–#46 and #62. |
| #46 | Product catalogue backend/admin dashboard specification | Documentation | Reconcile with #47 and #62; not implemented backend. |
| #45 | Enquiry schema/API/security test plan | Documentation | Reconcile with #42–#47 and #62. |
| #44 | Admin login UI and enquiry backend design | Documentation | Reconcile with #43, #45 and #47. |
| #43 | Secure admin authentication/login design | Documentation | Reconcile with #42, #44 and #47. |
| #42 | Draft admin foundation SQL migration | Draft SQL | Security review and disposable-database testing required; never apply to a live database without separate approval. |

## Key overlap and risk findings
1. PRs #54–#61 modify the same `v2/admin-preview.html` file. They must be evaluated as a coherent cumulative UI change. Avoid merging each branch independently without checking the resulting final file and conflicts.
2. PR #62 is a broad mixed-scope PR touching the admin preview, security scripts, SQL drafts and many architecture documents. Split conceptual review into: browser demo, SQL/RLS draft, and documentation/test assets.
3. PRs #42–#47 are largely related design/specification work for the same future admin backend. Consolidate duplicate requirements and ensure the SQL/API/security contracts agree before implementation.
4. PRs #48–#53 are SMARTEJ AI planning, research and a static demo. They should not be confused with the SMARTEJ TECHNOLOGIES website release or described as production AI.
5. PRs #63 and #64 are overlapping release-readiness documentation. Select one canonical checklist after line-by-line comparison.
6. The release branch is ahead of main by 12 commits and contains 6 changed paths. Review those commits and the PR #65 diff before considering any merge. Do not assume every open PR is already included in the release branch.

## Recommended release sequence

### Gate A — Protect and verify
- Keep `main` unchanged until the final review.
- Confirm current branch protection and required checks before any merge.
- Inspect the complete PR #65 diff and its commit history.
- Confirm the PR #65 and PR #62 static workflow results; retain manual QA as NOT TESTED until evidence is recorded.
- Run repository static checks against the exact release candidate commit.
- Verify no secrets, real customer data, paid API calls, or unexpected third-party scripts were introduced.

### Gate B — Resolve documentation and code overlap
- Compare #63 against #64 and nominate one canonical launch checklist.
- Compare #54–#61 cumulatively and nominate one coherent admin preview candidate.
- Review #62's code and SQL independently; do not treat the draft schema or preview as a live admin service.
- Reconcile #42–#47 backend/security documents into one consistent technical baseline.

### Gate C — Manual QA
- Test the public website and Business Suite on a real Android device.
- Check navigation, page layout, GST calculations, invoice save/reload, stock, income/expense, customer records, JSON backup/restore, CSV export, screen rotation and browser storage persistence.
- Check Odia/Hindi/English rendering and key workflows.
- Record actual pass/fail results; do not mark untested checks as passed.

### Gate D — Release decision
- Release only features that passed the relevant checks.
- Label browser-only previews and local-storage-only features honestly.
- Do not claim secure login, cloud backup, live AI, payment processing, GST filing integration, or production admin backend unless implemented and independently tested.
- Prepare rollback instructions and confirm GitHub Pages deployment status after an approved release action.

## Explicit boundaries
- No PR merge, branch deletion, deployment, database provisioning, paid subscription, paid API, external account creation, permission change, or production data migration is authorized by this plan.
- Obtain separate explicit founder approval for each consequential action, with the exact target and scope stated.
- Maintain the ₹0 constraint. Stop and ask before any action that may incur a charge.

## Current decision
Audit correction applied: the earlier 7-commit/4-path figures were stale; the current comparison is 12 commits ahead and 6 changed paths. PR #65 and PR #62 automated static checks passed, but Android/mobile QA, accessibility QA, full browser interaction QA, and live PostgreSQL/RLS testing remain NOT TESTED. Keep PR #65 in draft until all required release gates are evidenced. No PR was merged and no deployment or paid service was activated. The 2027-01-01 date is a target, not a guarantee.


## Current verification refresh — 2026-12-25

The inventory above is a historical 2026-12-24 snapshot, not a current complete list. The following five release-related PRs were directly rechecked on 2026-12-25:

| PR | Head branch | Exact head SHA | State | Base | Current note |
|---|---|---|---|---|---|
| #62 | `feature/admin-dashboard-consolidated-preview` | `48196dfcb9b0c7b7f72b4967e7ca15d069f8f360` | Open / Draft | `main` | 10/10 exact-head Actions success before latest QA-matrix doc refresh; now has a new commit and must be rechecked |
| #63 | `docs/phase1-release-readiness-checklist` | `9ea0003e50541a9602d638f1907c465c19c9ecab` | Open / Draft | `main` | Checklist reconciled with #64/#66; no Actions runs returned for exact head |
| #64 | `docs/launch-readiness-checklist` | `04fc00d172a8ec417f082dd4fd965c9ae1921395` | Open | `main` | Launch gates updated; no Actions runs returned for exact head |
| #65 | `release-2027-01-01` | `bfea968e5f87eeea46a155f27dae902bd454dc81` | Open / Draft | `main` | Admin foundation migration remains an unexecuted draft; do not merge or execute |
| #66 | `audit/pr65-admin-foundation-review` | `fc1dfa8b34642af06d829a9d626de597e92d30d8` | Open / Draft | `feature/admin-dashboard-consolidated-preview` | Static review only; 10/10 exact-head Actions success |

GitHub compare metadata reports PR #62's feature branch 291 commits ahead of `main`, #63 and #64 each 2 commits ahead, #65 10 commits ahead, and #66 1 commit ahead of its feature-branch base. These are branch divergence counts, not completion percentages. The large #62 branch diff is a material review risk; do not merge based only on green CI or the mergeable flag.

PR #66 is intentionally based on the #62 feature branch. It is not a standalone mainline change and should be considered in that dependency context. PR #63 and #64 are complementary rather than duplicates: #63 tracks Phase 1 preview acceptance, while #64 covers production backend/operations/launch gates.

### Latest verification boundary

- PR #62's exact-head CI was 10/10 success at `48196dfcb9b0c7b7f72b4967e7ca15d069f8f360`. The QA matrix refresh then created a new head commit `b26afbd98bc78833318f043bf07fd978d6627696`; do not carry the earlier CI result forward to the new SHA until fresh Actions results are observed.
- PR #66's exact-head CI was 10/10 success at `fc1dfa8b34642af06d829a9d626de597e92d30d8`.
- PR #63/#64 current exact heads returned no Actions runs in the available checks; report as no run observed, not pass or fail.
- PR #65 exact-head CI was not revalidated in this refresh.
- No merge, deployment, database provisioning/migration, paid service, or production data use occurred.
- Android/admin browser runtime QA, independent security/privacy review, production backend/authentication, backup/restore, and accounting/GST certification remain open blockers. The 2027-01-01 target is not a readiness guarantee.


## Evidence refresh — 2026-12-25

### Exact-head CI snapshot
- PR #62 head b26afbd98bc78833318f043bf07fd978d6627696: 10/10 workflow runs completed successfully on this recheck. These include static site checks and disposable/synthetic SQL/RLS/API guardrails. They do not establish browser runtime QA, Android QA, production database security, or production readiness.
- PR #63 head 9ea0003e50541a9602d638f1907c465c19c9ecab: 1/1 workflow successful (previously recorded exact-head result; recheck not performed in this update).
- PR #64 head 04fc00d172a8ec417f082dd4fd965c9ae1921395: 1/1 workflow successful (previously recorded exact-head result; recheck not performed in this update).
- PR #65 head d03ee1eba5fbdb68c0bcabe7c84c1541c83406f6: no workflow run was returned for this exact head in the prior check; do not infer success.
- PR #66 head fc1dfa8b34642af06d829a9d626de597e92d30d8: 10/10 workflow runs successful on the prior exact-head check; this is a documentation-only static review, not an independent security audit.

### Migration review boundary
The PR #65 migration remains a development-only candidate and has not been executed. Its current SQL includes SECURITY DEFINER role-check logic, client grants on product CRUD, RLS policies, and server-only audit-table intent. Before any database use, review must verify function owner/effective privileges, role lifecycle/bootstrap, product attribution invariants (including preventing unauthorized changes to created_by), role-specific product scope, audit writer implementation, and safe repeat/recovery behaviour. Existing PR #66 findings remain open review items; passing disposable workflows does not close them.

### Current release decision
All PRs remain unmerged in this work session. Production release remains HOLD / NOT READY until manual Android/browser QA, independent security/privacy review, and approved production architecture and operational controls are evidenced. No database migration, deployment, paid service, or live customer-data operation was performed.


## Branch comparison refresh — 2026-12-25
The latest compare against main reports 12 commits ahead, 0 behind, and 6 changed paths. The six paths are ADMIN_INVITATION_AND_FOUNDER_BOOTSTRAP.md, DATABASE_SECURITY_REMEDIATION_CHECKLIST.md, RELEASE_PR_CONSOLIDATION_PLAN.md, scripts/check_v1_homepage.py, supabase/migrations/202612240001_admin_foundation.sql, and v2/products.html. The updated consolidation-plan document is included in this count. PR #65's latest documentation commit has no workflow run returned for its exact SHA, so its CI status remains unverified.


## Additional migration test specification
See docs/PR65_PRE_EXECUTION_TEST_PLAN.md for the pre-execution positive/negative authorization matrix, SECURITY DEFINER ownership checks, role lifecycle, product attribution invariants, audit integrity, migration drift/recovery tests, and evidence required before reconsideration. It is a test plan only; it does not authorize environment provisioning or SQL execution.


## Consolidated verification snapshot — 2026-12-25

Release branch comparison immediately before this documentation refresh: 16 commits ahead of main, 0 behind, 7 changed paths. The branch includes the PR #65 migration candidate and documentation; this divergence is not approval to merge.

Exact-head GitHub Actions recheck:
- PR #62 b26afbd98bc78833318f043bf07fd978d6627696: 10/10 completed successfully.
- PR #63 9ea0003e50541a9602d638f1907c465c19c9ecab: 1/1 completed successfully.
- PR #64 04fc00d172a8ec417f082dd4fd965c9ae1921395: 1/1 completed successfully.
- PR #65 67db5bbdb334f85d173db324f362c338de1aacb5: one workflow was queued/in progress at recheck; no completed result was returned.
- PR #66 fc1dfa8b34642af06d829a9d626de597e92d30d8: 10/10 completed successfully.

This documentation refresh creates a new commit on the PR #65 release branch, so the PR #65 exact-head CI result above does not apply to the resulting new SHA. Recheck CI against the new head before reporting its result. All successful CI evidence above is limited to the exact SHAs stated and does not establish manual browser/Android QA, Supabase/PostgREST production configuration, independent security review, or production readiness.

## Release decision remains HOLD
PR #65 migration is unexecuted and NOT APPROVED FOR EXECUTION. PRs remain unmerged. Browser and Android manual checks remain NOT RUN. No live database, deployment, paid service, or real customer data was used. See docs/PR65_PRE_EXECUTION_TEST_PLAN.md for the expanded pre-execution test matrix.


## Fresh branch and workflow verification — 2026-12-25 (latest check)

- PR #62 feature branch `feature/admin-dashboard-consolidated-preview` compares as **292 commits ahead, 0 behind** `main`. GitHub compare returned a broad 74-file diff (including 10 workflows, many security/design documents and test scripts, plus the admin preview). This large cumulative scope is a mandatory full-diff review stop; green CI is not sufficient for merge approval.
- PR #62 exact head `b26afbd98bc78833318f043bf07fd978d6627696`: 10/10 Actions completed successfully. This is synthetic/disposable CI evidence only.
- PR #63 exact head `9ea0003e50541a9602d638f1907c465c19c9ecab`: 1/1 Actions completed successfully.
- PR #64 exact head `04fc00d172a8ec417f082dd4fd965c9ae1921395`: 1/1 Actions completed successfully.
- PR #65 release branch head before this documentation update `e07bdd8e0ea14a1639d905edfe2b2e577aba7048`: 1/1 workflow completed successfully. A new commit created by this update requires a fresh exact-head CI check.
- PR #66 exact head `fc1dfa8b34642af06d829a9d626de597e92d30d8`: 10/10 Actions completed successfully.
- `release-2027-01-01` compared with `main` at the start of this update: 17 commits ahead, 0 behind, 7 changed paths. This branch includes an unapproved, unexecuted admin-foundation SQL migration.

### Decisions unchanged

1. Keep all PRs unmerged. Do not merge the 292-commit PR #62 branch without a complete file-by-file and commit-history review.
2. Keep PR #65 migration unexecuted. Static review findings remain unresolved in implementation: SECURITY DEFINER owner/effective privileges, trusted founder bootstrap/role lifecycle, immutable product attribution, scoped product-manager authorization, trusted append-only audit writer, and safe rerun/drift/recovery behavior.
3. Browser runtime QA, Android tests AND-01 through AND-15, accessibility checks, production Supabase/PostgREST verification, backup/restore drill, and independent security/privacy review remain NOT RUN or NOT VERIFIED.
4. No paid service, database provisioning, SQL execution, real customer data, merge, or deployment was performed.

All commit hashes and workflow counts above are snapshots, not permanent status. Recheck the exact branch head before relying on CI.


## Admin preview source-review refresh — 2026-12-25

A static source review of `v2/admin-preview.html` on PR #62's feature branch has been added at `docs/PR62_ADMIN_PREVIEW_STATIC_SOURCE_REVIEW.md`.

### Findings
- Positive: the reviewed preview avoids the common HTML injection sinks `innerHTML`, `outerHTML`, `insertAdjacentHTML`, `eval`, `new Function`, and `document.write`; inspected product rendering uses DOM creation and `textContent`.
- Positive: localStorage input is parsed/shape-checked and collection sizes are bounded in the inspected modules; UI copy clearly identifies browser-only demo storage and warns against real customer/password data.
- Positive: responsive CSS breakpoints and some ARIA/status semantics are present; the aggregate report CSV helper applies formula-prefix protection and CSV quoting.
- Limitation: none of these source observations prove runtime correctness, complete accessibility, security, or production readiness. LocalStorage remains user-editable, same-origin browser storage and is not an authenticated database or backup.
- Manual Android/desktop browser QA, keyboard/screen-reader/zoom checks, each module's form/export behavior, console/network review and real-world usability remain NOT RUN.

### Exact-head CI refresh
- PR #62 SHA `b26afbd98bc78833318f043bf07fd978d6627696`: 10/10 Actions completed successfully. The static source-review document then created a new head commit `4ab1b09a91871e5da7cdc2db50451898e62d0384`; no Actions run was returned for this new SHA at the time checked.
- PR #65 release branch SHA `7868d515245122cd32e78120e9e78a5da04fa8c0`: 1/1 Static site checks completed successfully.
- PR #62 remains 292 commits ahead of main before the source-review doc commit. Full branch history and cumulative diff still require review.

### Decision
Keep PR #62 draft and unmerged. Treat the admin console strictly as a fictional-data browser preview. No live authentication, database, real customer data, merge, deployment, paid service, or production action was performed.


## Exact-head verification refresh — 2026-12-25 (late session)

### Current pull-request and CI evidence
- PR #62 remains Open / Draft / unmerged, base `main`, head `4ab1b09a91871e5da7cdc2db50451898e62d0384`. Its exact-head Actions query returned 10/10 runs, all completed with conclusion `success`.
- PR #65 remains Open / Draft / unmerged, base `main`, head `f8359ee994fe62c6775a68c3008374422485e968`. Its exact-head Actions query returned 1/1 run, `Static site checks`, completed with conclusion `success`.
- These results apply only to the exact SHAs above. They do not establish runtime browser/Android behavior, production database security, accessibility, or release readiness.

### Additional read-only workflow source inspection
- All 10 workflow files changed in PR #62 were inspected at the feature branch head.
- Each declares `permissions: contents: read`; no additional GitHub write permission, deployment environment, or secrets reference was observed in these workflow sources.
- The workflows use GitHub-hosted runners, checkout/setup actions, and disposable PostgreSQL/PostgREST service containers for the relevant candidate tests. This source inspection is limited to those 10 workflow files; it is not a full supply-chain or repository-wide workflow audit.
- The static site workflow packages a V2 preview artifact for seven days; it does not deploy the site.

### PR #65 migration disposition remains unchanged
- The proposed migration `supabase/migrations/202612240001_admin_foundation.sql` was reread. The static review in PR #66 still identifies unresolved ownership/effective-privilege, founder/admin lifecycle, product attribution, product-manager scope, trusted audit writer, and repeat/recovery issues.
- The PR #65 pre-execution test plan explicitly remains a specification only. No SQL was executed, no Supabase project was provisioned, and no credentials or real data were used.
- **Decision: HOLD.** Do not merge, deploy, or execute the migration. Manual browser/Android QA and independent security/privacy review remain outstanding.

No merge, deployment, paid service, database provisioning, migration, or real-customer-data action occurred in this refresh.


## Fresh evidence refresh — 2026-12-26

Read-only GitHub verification performed against the current repository state:

- `release-2027-01-01` compares as **20 commits ahead, 0 behind** `main`, with 7 changed paths. The changed paths include the draft admin-foundation SQL migration, Business Suite code, and security/release documentation. This branch is not approved for merge.
- Workflow runs returned for PR #62 candidate SHA `74029b1f96e7af4cdad3eb4c1f8bf81e53faf1ed`: **10/10 completed successfully**. The run set includes static site checks and disposable/synthetic SQL/RLS/PostgREST guardrails.
- Workflow run returned for PR #65 candidate SHA `d03ee1eba5fbdb68c0bcabe7c84c1541c83406f6`: **1/1 Static site checks completed successfully**.
- Workflow runs returned for PR #66 review SHA `fc1dfa8b34642af06d829a9d626de597e92d30d8`: **10/10 completed successfully**.

These results apply only to the queried commit SHAs. They do not establish that those SHAs are still the current PR heads, nor do they prove browser runtime behavior, Android compatibility, production database security, accessibility conformance, or operational readiness. Re-query the exact current PR head before using CI as a release gate.

### Current release disposition

- **HOLD / NOT READY.** No PR merge, deployment, SQL migration execution, database provisioning, paid service, or real-customer-data operation was performed.
- Keep the admin console and Business Suite browser storage limited to fictional/test data. Do not enter passwords, customer records, or sensitive financial information.
- The migration in `supabase/migrations/202612240001_admin_foundation.sql` remains unexecuted and not approved for execution. Existing ownership/privilege, founder bootstrap/role lifecycle, product attribution/scope, audit-writer integrity, and rerun/recovery questions remain release blockers.
- Manual Android/browser interaction QA and independent security/privacy review remain outstanding.
- The January 1 target remains a target, not a guarantee. Maintain the ₹0 constraint; stop before any potentially paid action.


## Fresh locale-page existence check — 2026-12-26

The following release-branch paths were fetched successfully from GitHub and their HTML language tags and canonical URLs matched the expected locale path:

| Locale | File | Result |
|---|---|---|
| English | `index.html` | FOUND |
| Hindi | `hi/index.html` | FOUND |
| Odia | `or/index.html` | FOUND |
| Bengali | `bn/index.html` | FOUND |
| Tamil | `ta/index.html` | FOUND |
| Telugu | `te/index.html` | FOUND |
| Marathi | `mr/index.html` | FOUND |
| Gujarati | `gu/index.html` | FOUND |

This verifies repository file presence and basic locale metadata only. It does not verify rendered translations, navigation behavior, mobile layout, accessibility, or the published GitHub Pages deployment. Those checks remain pending manual/browser QA.


## Static locale structure and asset-path review — 2026-12-26

A read-only repository inspection was performed across all eight locale homepages on `release-2027-01-01`:

- All eight files have the expected `html lang` value and canonical locale URL.
- Each file contains exactly one H1 and four product-card articles.
- No duplicate HTML IDs or unresolved in-page hash-link targets were found by the lightweight source inspection.
- Each homepage references its locale-specific JavaScript asset, and all eight referenced files were fetched successfully from the same branch.
- A Content Security Policy meta tag was present in each homepage.

**Limitations:** This is source-level inspection, not execution of the Python QA script or JavaScript, not an HTML validator, and not browser/device testing. It does not prove that translations are accurate, language switching works, relative assets load in GitHub Pages, or that the live deployment matches this branch. English privacy disclosure wording is not directly comparable to the translated pages by an English-only string check; translated disclosure copy still needs human review.


## Locale JavaScript parity review (2026-12-26)

Read-only inspection of all eight locale scripts on `release-2027-01-01` found a material parity difference that requires browser QA before release:

- `assets/js/main.js`, `hi.js`, `bn.js`, `ta.js`, `te.js`, `mr.js`, and `gu.js` each expose the shared three-function set (`applyLanguage`, `setMenuOpen`, `closeModal`) and 10 `addEventListener` occurrences.
- `assets/js/or.js` additionally defines `openServiceEnquiry` and contains 13 `addEventListener` occurrences. Its enquiry submission path also differs: it has a separate status-message/fallback-copy flow, while the other scripts use different alert/copy handling.
- This establishes source-level divergence only. It does not establish that any page is broken; the Odia script may intentionally contain locale-specific improvements. However, the difference means the eight pages cannot yet be treated as behaviorally equivalent based on static checks.
- Before release, compare the relevant HTML element IDs and event bindings, then test navigation, language switching, service enquiry, contact form validation, share/copy fallback, and modal/menu behavior on Android and desktop for all eight locales (or a documented representative matrix with shared-code proof).
- Do not “normalize” or overwrite the Odia script automatically: first establish intended behavior and verify that no locale-specific feature would be lost.

Status: **manual cross-locale behavior QA remains a release gate**. No runtime browser or Android test was performed as part of this review.


## Product-detail route and DOM-hook audit (2026-12-26)

A further static audit compared every homepage's JavaScript `getElementById(...)` references with the IDs present in its HTML, and checked the product-detail routes:

- All eight locale homepages contain their referenced JavaScript element IDs; no missing `getElementById` targets were found.
- All eight homepages include a language selector and contact form, and all have unique HTML IDs.
- Seven homepages (English, Hindi, Bengali, Tamil, Telugu, Marathi, Gujarati) link product-card detail actions to a sibling `products.html` route, but those seven files return 404 on the release branch.
- The Odia route `or/products.html` exists. Its four product descriptions and prototype/readiness disclosures are present.
- The shared Business Suite route `v2/products.html` exists and is linked from the Odia Business card; it remains a browser-only prototype, not a verified production service.
- This is a confirmed source-tree routing gap, not merely a browser-test limitation. Product-detail navigation for seven locales is therefore a release blocker until the routes are created or the links are deliberately redirected to valid destinations.
- No route was silently redirected and no translated product page was fabricated during this audit.

Status: **product-detail route parity is incomplete across seven of eight locales**. Re-test every product-card link after remediation, including GitHub Pages path resolution.


## Correction — product-detail route audit recheck (2026-12-26)

The earlier product-detail route finding above was based on an incorrect interpretation of the homepage links and is superseded by this recheck.

- Re-fetched all eight homepage files from `release-2027-01-01` and enumerated their product-related href values.
- English homepage links to `./v2/products.html`; Hindi, Bengali, Tamil, Telugu, Marathi, and Gujarati homepages link to `../v2/products.html`. Both relative paths resolve to the shared existing `v2/products.html` route from their respective homepage locations.
- Odia homepage links its AI, Software, and Innovation cards to `or/products.html`, which exists; its Business card links to `../v2/products.html`, which also exists.
- Therefore, the prior claim that seven locale product-detail routes return 404 is **withdrawn**. This source-level check found no missing product route among the eight homepage product-card links.
- This does not replace browser testing of GitHub Pages path resolution or the actual product workflows. The shared Business Suite remains a browser-only prototype and not a production service.

Status: **source-level product-card destination check passed; live browser/device route verification remains not run**.
