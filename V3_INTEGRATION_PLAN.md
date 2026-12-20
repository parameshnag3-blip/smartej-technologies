# SMARTEJ TECHNOLOGIES — V3 Integration Plan

## Goal
Create one coherent public website by combining V2's modern company-site structure with the useful V1 language pages, SEO foundations and existing standalone prototype—without deleting working pages or implying unfinished products are live.

## Current verified baseline
- V2 is the primary experience under `/v2/`; the root `index.html` redirects visitors to it.
- V2 includes Home, Services, Products, Privacy and Terms pages, plus an eight-language in-page translation selector.
- V1 full-language homepages remain in `/hi/`, `/or/`, `/bn/`, `/ta/`, `/te/`, `/mr/` and `/gu/`.
- V1 also contains a standalone Business AI front-end prototype. It uses browser-local sample data and is not a production cloud/AI service.
- Root sitemap includes legacy language URLs; V2 has its own sitemap. Google Search Console ownership verification is present on the legacy localized pages.
- Do not assume Google indexing or a successful live deployment until independently checked.

## V3 product decisions
1. Keep V2 as the canonical main design and preserve its existing URLs wherever possible.
2. Preserve all V1 localized pages during the integration. Do not mass-move or delete URLs; avoid breaking indexed links.
3. Make language choices clear: V2's selector changes the main site's translated interface; the legacy full-language pages remain reachable as separate localized landing pages.
4. Keep the Business AI demo clearly labelled as a prototype and retain its data/privacy warning.
5. Keep Services, Products, Privacy Policy and Terms reachable from the main navigation/footer.
6. Do not invent a business address, phone number, email, customers, certifications, jobs, prices or operational capabilities.
7. Do not add a non-working enquiry form. Add a real contact workflow only after an official destination and backend are configured and tested.
8. Never expose API keys, credentials or private data in client-side files.

## Work phases and acceptance criteria

### Phase 0 — Audit and safe baseline
- Inventory all current root, V1 locale, V2, asset, SEO and workflow files.
- Record existing URLs and preserve a rollback point through Git history.
- Confirm automated checks and note any pre-existing warnings.
**Done when:** the file inventory and baseline checks are recorded; no existing page has been removed.

### Phase 1 — V1 + V2 integration
- Keep V2 as the default landing experience.
- Add clear access to the seven full-language V1 landing pages without replacing V2's translated selector.
- Ensure localized pages link back to the main V2 experience and retain correct canonical/hreflang metadata.
- Check every navigation and footer link.
**Done when:** visitors can reach all eight language experiences and return to the main site on mobile and desktop.

### Phase 2 — SEO consolidation
- Maintain one authoritative root sitemap that includes the canonical V2 pages and all retained localized pages.
- Remove duplicate/conflicting sitemap entries only after validating their targets.
- Check canonical URLs, reciprocal hreflang sets, robots.txt and Google verification.
- Keep the V2 sitemap as a compatibility endpoint only if it remains accurate.
**Done when:** XML parses, every listed URL resolves, canonical/hreflang references are consistent, and Search Console can fetch the sitemap. Indexing is not guaranteed.

### Phase 3 — Content and trust
- Align company description, product status labels and disclosures across languages.
- Identify the Business AI demo as a browser-only prototype, not a live AI product.
- Review privacy/terms text for actual website behaviour; do not claim services or legal compliance that are not implemented.
- Add official contact details only after they exist and are tested.
**Done when:** no page makes unsupported claims or advertises a non-functional workflow.

### Phase 4 — Quality and release
- Run repository checks, JavaScript syntax checks, link checks and HTML/XML validation.
- Manually inspect narrow mobile, tablet and desktop layouts.
- Check keyboard navigation, labels, contrast, page titles, descriptions and 404 behaviour.
- Merge only passing changes to `main`; then verify the actual GitHub Pages deployment and public URLs.
**Done when:** checks pass, the deployed pages load, and release status is reported accurately.

## Non-goals for V3
- No paid hosting, paid plugins or paid AI APIs without explicit budget approval.
- No user accounts, payment collection, customer database or production AI backend in this static-site release.
- No deletion of V1 or V2 content merely to make the repository look simpler.

## Immediate next task
Complete Phase 0 inventory and record the V3 plan. Then implement Phase 1 on a dedicated branch, review it, and only then merge.


## V3 architecture resolution — 20 December 2026
- The `v3-integration` branch root is the unified V1 + V2 + V3 candidate homepage; it uses the V3 responsive visual system, retains the V1 language selector and localized routes, and links to V2 detailed Services and Products pages.
- The V2 homepage remains available at `/v2/` for compatibility. The separate `/v3-preview.html` remains an isolated review preview and is not the candidate root.
- Production `main` remains unchanged and continues to serve the existing V2 experience until manual QA is complete and the release is approved.


## V3 validation update — 20 December 2026

- GitHub Actions static-site validation passed on run #91 for commit `ea77a802c554e742fb4b61d2ac533cbcfaee0811`.
- All validation steps completed successfully: HTML/local links/sitemap, V2 pages and language support, V2 JavaScript syntax, JavaScript syntax, and isolated V2 preview packaging.
- V3 preview source review: viewport metadata, skip link, main landmark, eight language options, responsive single-column layouts, mobile navigation open state, and mobile card layout are present.
- Contact form copy now accurately explains that submissions remain on the device and must be shared/copied by the visitor; there is no server-side submission.
- Limitation: responsive behavior was reviewed in source only. No real Android browser, screen-reader, or cross-device visual test has been performed.
- Pull Request #4 remains open and draft. Do not merge or claim V3 is live until final review and deployment verification are completed.


## Preview SEO isolation — 20 December 2026
- The V3 preview is a review-only page, not the production homepage. It is marked `noindex,follow`, has no canonical claim against the production root, and no production hreflang alternates.
- Its Open Graph URL points to the preview path. The root production route continues to redirect to V2.
- The static validation script now enforces these preview-specific SEO rules.


## Final QA review — 20 December 2026
- Added `V3_FINAL_QA_REVIEW.md` with the automated results, security-source-review scope, translation-structure findings and release gates.
- GitHub Actions PR run #95 passed the HTML/local-link/sitemap, V2/language, and JavaScript syntax/package checks.
- Source review found the expected eight language dictionaries. Human proofreading by fluent readers is still required; dictionary presence is not proof of translation quality.
- Responsive and accessibility features were checked in source. Real Android/iOS, keyboard-only and screen-reader testing remain outstanding.
- The contact form is a local message-preparation workflow only; it does not submit to a server or store enquiries.
- Keep PR #4 in draft and do not merge or call V3 live until the hands-on checks in the QA report are completed.


## Latest CI confirmation — 20 December 2026
- GitHub Actions PR run #96 completed successfully for commit `07fd90836536270002fb9c4c246799ccd50f3a44`.
- This confirms the automated static-site checks also pass on the latest reviewed branch head. It does not replace real-device, accessibility or native-speaker checks.
- PR #4 remains a draft; production V3 release is still blocked on the manual checks listed in `V3_FINAL_QA_REVIEW.md`.
