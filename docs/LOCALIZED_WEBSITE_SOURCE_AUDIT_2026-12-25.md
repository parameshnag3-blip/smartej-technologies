# Localized website source audit — 2026-12-25

Status: read-only source inspection of the `release-2027-01-01` branch. This is not a rendered-browser or device QA sign-off.

## Pages inspected

The English homepage and all seven localized homepage files were retrieved:
- `index.html` — English
- `hi/index.html` — Hindi
- `or/index.html` — Odia
- `bn/index.html` — Bengali
- `ta/index.html` — Tamil
- `te/index.html` — Telugu
- `mr/index.html` — Marathi
- `gu/index.html` — Gujarati

Each retrieved homepage contains an HTML language attribute, a canonical link, product-related content, and contact-related content. The seven localized files and the English homepage are present on the inspected release branch.

Also retrieved:
- `privacy.html`
- `terms.html`
- `sitemap.xml`
- `scripts/check_site.py`
- `assets/js/main.js`

## What this source audit establishes

- The eight homepage source files exist on the inspected release branch.
- Each homepage source includes a declared HTML language and canonical link.
- Each homepage source contains content markers related to products and contact.
- Privacy and terms pages are present and contain language/canonical metadata.
- A static site checker and shared JavaScript asset are present.

## What it does not establish

This inspection does not prove:
- that all translated copy is complete, accurate, or professionally reviewed;
- that the language selector routes to the correct page in a real browser;
- that the English and Odia hero/banner visuals render separately as intended;
- that every button, product link, contact interaction, and mobile menu works at runtime;
- that the site is free of visual overflow, accessibility defects, console errors, or broken links in deployed GitHub Pages;
- that Google has indexed any page.

## Required manual release checks

On a real mobile browser and desktop browser, test all eight language routes, language switching, navigation anchors, product-card links, privacy/terms links, contact flow, keyboard focus, menu open/close, responsive layout, and browser console/network errors. Confirm the exact deployed commit and Pages deployment status before describing the candidate as live.

## Cost and deployment boundary

This audit used repository source inspection only. No paid service, production data, deployment, merge, or production database change was used or authorized.
