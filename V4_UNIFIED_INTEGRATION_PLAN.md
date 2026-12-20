# SMARTEJ TECHNOLOGIES — V1 + V2 + V3 Unified Final Integration Plan

**Date:** 20 December 2026  
**Status:** Integration specification on `v3-integration`; not a production release.

## Product decision

Combine the useful work from V1, V2 and V3 into one coherent website. Do not create or label a V4 unless a substantial new product generation is genuinely required. This task is one unified final release, not a fourth disconnected website.

## What each version contributes

- **V1:** preserve the seven full-language landing pages and their existing public URLs; retain useful existing content and SEO references.
- **V2:** retain the proven company-site information architecture and working Home, Services, Products, Privacy and Terms content.
- **V3:** use its stronger visual system, responsive layout, accessible interaction patterns, security headers/policies and improved metadata where these are compatible with V1/V2 content.

## Target unified final architecture

1. Root `/` becomes the single canonical English homepage after release approval.
2. Root navigation links to Services, Products, About/Company information, Contact, Privacy and Terms.
3. Language selector provides English, Hindi, Odia, Bengali, Tamil, Telugu, Marathi and Gujarati.
4. Existing V1 language URLs (`/hi/`, `/or/`, `/bn/`, `/ta/`, `/te/`, `/mr/`, `/gu/`) remain available and are linked from the shared navigation/footer.
5. Existing V2 URLs (`/v2/`, `/v2/services.html`, `/v2/products.html`, `/v2/privacy.html`, `/v2/terms.html`) remain valid during transition; do not delete or break them. They may redirect only after equivalent unified destinations exist and redirect behaviour is tested.
6. V3 preview is the design source, not a second live homepage. Once the unified final is accepted, remove its `noindex` preview-only treatment from the integrated root; retain or redirect the old preview URL deliberately.
7. Keep the Business AI experience labelled as a browser-only prototype unless a real backend is built and verified.
8. Product/service status must be explicit: Available, Pilot/Prototype, or Planned.

## Integration rules

- Preserve accurate company identity and existing verified claims; do not invent clients, testimonials, offices, email addresses, phone numbers, revenue, certifications or partnerships.
- Do not claim production AI, accounts, payments, customer database or server-side contact handling unless implemented and tested.
- No API keys or secrets in browser code.
- Keep privacy and terms aligned with actual data collection and site behaviour.
- Preserve canonical URLs, sitemap validity, Search Console verification and old inbound links.
- Maintain mobile-first responsive layout, semantic landmarks, skip links, visible keyboard focus, reduced-motion support and readable contrast.
- Keep the site static and free/low-cost until a genuine business requirement justifies backend/hosting spend.

## Implementation sequence

### A. Freeze and inventory
- Record current V1, V2 and V3 routes/assets and retain Git rollback history.
- Review the complete V3/V2 diffs and all route-specific metadata.
- Confirm the current CI result against the latest branch head before further edits.

### B. Build the integrated final root
- Adapt V3 visual components into the root homepage.
- Port V2's complete content and functional sections; do not lose existing useful content.
- Integrate language navigation and preserve localized V1 pages.
- Consolidate duplicate CSS/JS only when behaviour is unchanged.
- Align header, footer, navigation, legal links and product status across all pages.

### C. URL and SEO compatibility
- Root sitemap lists only canonical final URLs and retained localized pages.
- Old V2 URLs remain valid or receive tested redirects to equivalent unified-final pages.
- Set canonical and reciprocal hreflang metadata correctly; no preview URL should be indexed as a duplicate.
- Validate every sitemap URL, internal link, robots rule and verification tag.

### D. Quality gates
- Automated HTML, local-link, sitemap, JavaScript syntax and security-source checks pass.
- Test narrow and wide mobile plus desktop layouts.
- Test mobile menu, language selector, all links, forms/disclosures, 404 and browser back navigation.
- Keyboard-only, visible focus, skip link, form labels, screen-reader and contrast review.
- Native-speaker proofreading of all seven non-English pages.
- Verify actual GitHub Pages deployment after merge.

## Release rule

Do not merge or call the unified final production-ready until the full diff is reviewed, latest CI is green, and all required manual checks are completed or explicitly recorded as outstanding with the site kept in a safe release state. A green CI run alone is not proof of production readiness.

## Current status

- PR #4 remains a draft integration branch.
- The integration branch root now uses the V3 visual system as the unified homepage; it links to V2's detailed Services and Products pages and retains the V2 homepage as a compatibility route.
- `v3-preview.html` remains a review-only preview; the integration branch root is the candidate unified homepage, not production.
- The latest integration commit must be checked for its own workflow result; older green runs do not certify newer commits.
- The root now combines V3 responsive design, V1 eight-language selector and links to the retained V1 localized landing pages, plus V2's full Services and Products detail routes and V2 homepage compatibility link. Full route-by-route and device QA are not yet certified.
- V1 localized pages and V2 service/product/legal routes remain preserved as separate compatibility pages.
- Real-device, accessibility and native-language manual review remain outstanding.
