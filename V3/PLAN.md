# SMARTEJ TECHNOLOGIES — V3 Development Plan

**Status:** Planning and isolated development  
**Branch:** `v3-development`  
**Baseline:** V2 development  
**Live site:** V1 remains unchanged until a separately approved release.

## V3 objective

Turn the existing multilingual information website into a clearer, more credible product-and-business website while preserving the working V1 and V2 code. V3 is a development track, not a public launch.

## Non-negotiable safeguards

- Do not modify or deploy to `main`, V1, or the live GitHub Pages site during V3 development.
- Keep V2 and its existing verification history intact.
- Work only on `v3-development`; integrate through review after checks pass.
- Do not imply that demo products, AI features, forms, payments, accounts, or backend services are live when they are not.
- Do not collect sensitive customer information in a static front-end demo.
- Preserve the existing Google verification tag, SEO metadata, sitemap, robots rules, accessibility support, and language routes unless a verified improvement requires a change.

## V3 workstreams

### 1. Website experience
- Audit the existing English and seven translated routes.
- Improve navigation clarity, mobile usability, page hierarchy, and calls to action.
- Make the company identity, what it does, and what is currently available immediately understandable.
- Ensure consistent footer, contact information, legal links, and language switching.

### 2. Product and service presentation
- Separate available services from concepts, prototypes, and future roadmap items.
- Add clear product/service detail sections with honest status labels.
- Make the Business AI prototype limitations visible wherever it is promoted.

### 3. Trust and contact
- Review privacy, terms, contact details, and form behaviour.
- Keep forms explicitly labelled as non-submitting/browser-only until a secure backend is implemented.
- Avoid fake testimonials, invented clients, unsupported claims, and fabricated metrics.

### 4. Multilingual quality
- Validate all eight languages: English, Hindi, Odia, Bengali, Tamil, Telugu, Marathi, and Gujarati.
- Check navigation labels, page content, metadata, links, and fallback behaviour.
- Do not mark a language complete until a content review is done.

### 5. Technical quality
- Run the existing site checker and JavaScript syntax checks.
- Add checks for language routes, missing assets, accessibility basics, and broken internal links where practical.
- Test responsive layouts at common mobile and desktop widths.
- Review security headers/CSP and avoid introducing unnecessary third-party scripts.

## Release gates

V3 must not go live until:
1. All automated checks pass.
2. All eight language routes are reviewed.
3. Mobile and desktop checks are complete.
4. Links, forms, legal pages, SEO, and sitemap are checked.
5. V1 rollback path is confirmed.
6. A release summary is presented and the founder explicitly approves deployment.

## First execution sequence

1. Audit current V2 files and branch differences.
2. Record the V3 baseline and known limitations.
3. Prepare a page-by-page improvement checklist.
4. Implement the highest-value low-risk improvements in isolated commits.
5. Re-run checks after each workstream.

**Current limitation:** This document starts and governs V3. No production code has been changed and no public deployment has been made by this planning commit.
