# V3 Baseline Audit — 20 December 2026

Repository: `parameshnag3-blip/smartej-technologies`  
Audit branch: `v3-development`  
Scope: source review of homepage, shared JavaScript, quality-check script, and Odia route. This is a static source audit; no browser/device test has been run.

## Existing strengths to preserve

- Eight language homepage routes are present: English, Hindi, Odia, Bengali, Tamil, Telugu, Marathi, and Gujarati.
- Homepage includes canonical, hreflang, Open Graph, description, and Google site-verification metadata.
- Content generally distinguishes product research/prototypes from launched services.
- Contact form explains that messages remain on the visitor's device rather than being submitted to a server.
- JavaScript uses external files; focus-visible styling, reduced-motion support, mobile navigation, modal escape handling, and modal focus restoration are present.
- Existing checker validates required pages, metadata, internal links, sitemap URLs, prototype disclosures, and some security properties.

## Findings and planned treatment

### P1 — Translation dictionary contains a duplicate key
In `assets/js/main.js`, the English dictionary declares `emailPending` twice. JavaScript keeps the later value, silently overriding the earlier value. Remove the duplicate and ensure each language has one deliberate translation for this label.

### P1 — Language switching needs an end-to-end route test
The selector navigates to fixed GitHub Pages language routes and the script derives the language from the current path. This is a sensible static-site approach, but all eight routes need a browser test to confirm the selector, route, page language, and translated labels stay aligned.

### P1 — Translation completeness is not guaranteed by the current fallback
`applyLanguage` silently falls back to English whenever a translation key is absent. This prevents blank labels but can leave mixed-language pages unnoticed. Add a validation check that compares each language dictionary's keys with English and reports missing/extra keys. Review actual translations separately; key parity alone does not prove translation quality.

### P2 — Contact form needs usability verification
The form is device-local and uses Web Share or clipboard. Test cancel, clipboard permission denial, unsupported clipboard, invalid email, and keyboard-only use. Make sure the user always understands that no server submission occurred.

### P2 — Modal and mobile menu need browser-level accessibility tests
Source includes useful focus and Escape handling. Verify screen-reader names, focus order, background inertness, menu keyboard behaviour, and narrow-screen layout on real browsers.

### P2 — Existing automated checks can be expanded
The checker currently does not validate translation-key parity, duplicate translation keys, language-selector destinations, form behaviour, or modal/menu accessibility. Add deterministic static checks where possible; keep manual browser checks as a separate release gate.

## Out of scope for this audit

- No claim is made that Google has indexed the pages.
- No claim is made that the website has a live backend, real AI model, user accounts, payments, or server-side contact form.
- No production or GitHub Pages deployment was performed.
- No legal compliance opinion or security penetration test was performed.

## Next implementation order

1. Fix duplicate translation key and add dictionary-key parity validation.
2. Extend the static checker for language routes and language metadata.
3. Test form and navigation behaviour across browsers.
4. Review all eight translations and correct mixed-language strings.
5. Only then begin visual redesign work.

**Audit result:** Baseline reviewed; implementation findings recorded. Browser testing and automated execution remain pending.
