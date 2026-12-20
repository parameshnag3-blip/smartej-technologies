# V3 Baseline Audit

**Date:** 2026-12-20  
**Branch:** `v3-development`  
**Source baseline:** V2 snapshot at commit `5f7249b656d00a38e04d4c62ef87aca782fa62b1`  
**Audit type:** Repository/source inspection. Runtime/browser checks are not claimed as completed.

## Inventory observed
- Existing V1 site entry and seven localized routes: English, Hindi, Odia, Bengali, Tamil, Telugu, Marathi and Gujarati.
- Existing legal pages: privacy, terms and 404.
- V2 preview pages: `v2/index.html`, `v2/services.html`, `v2/products.html`, `v2/privacy.html`, `v2/terms.html`.
- V2 translation bundle: `v2/assets/i18n.js`.
- Existing validation scripts: `scripts/check_site.py` and `scripts/check_v2.py`.
- Existing GitHub Actions workflow: `.github/workflows/site-check.yml`.

## Existing automated coverage
- V1 page metadata, language attributes, heading count, canonical URL, local references, sitemap and robots checks.
- V2 page structure, language selector, translation markers, skip link/main landmark, duplicate IDs, fragment references, responsive CSS, image alt text, external-link rel attributes, and translation bundle checks.
- JavaScript syntax checks for the V1 language bundles and V2 translation bundle.
- Workflow was updated on this branch so pushes and pull requests targeting `v3-development` run these existing checks.

## Risks / gaps to address in V3
1. Current checks do not constitute a full security audit or prove secure server-side behavior.
2. Static GitHub Pages cannot safely hold API secrets or independently process secure form submissions.
3. Existing automated checks do not replace real-device Android testing, keyboard/screen-reader testing, browser-console review, or Core Web Vitals measurement.
4. SEO validation should explicitly test canonical/hreflang consistency across all eight languages and the V2 routes.
5. Product/service copy must clearly distinguish concepts and prototypes from live offerings.

## Current status
- [x] V3 branch exists independently.
- [x] V3 scope and release safeguards documented.
- [x] Existing CI checks now include the V3 branch.
- [ ] CI run on V3 reviewed and passed (pending GitHub Actions execution).
- [ ] Full mobile/accessibility/security/SEO manual audit.
- [ ] Any customer-facing page changes.

## Next task
Review the first V3 GitHub Actions run, fix only reproducible failures on this branch, then add dedicated V3 SEO and link checks. Do not merge or publish without explicit founder approval.
