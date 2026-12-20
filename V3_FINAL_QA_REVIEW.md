# Unified V1 + V2 + V3 Integration QA Review — 20 December 2026

## Scope and result

This review covers the unified V1 + V2 + V3 candidate on `v3-integration`. It is a source and automated QA review, not a live penetration test or physical-device certification. The candidate root combines the V3 responsive visual system, V1 language selector and localized routes, and V2 detailed Services/Products pages and compatibility homepage.

| Area | Result | Evidence / limitation |
|---|---|---|
| Repository validation | AUTOMATED PASS | GitHub Actions PR run #108 completed successfully for PR head `708215cda67336ac5836cf4bfd19920deb429292`. All eight workflow steps passed. |
| HTML, local links and sitemap | PASS | Workflow validation step passed. Root sitemap retains localized and legal pages; V2 compatibility sitemap remains separate. |
| V2 and language support | PASS | Workflow V2/language validation step passed. |
| JavaScript syntax | PASS | V2 and general JavaScript syntax checks passed. |
| Preview packaging | PASS | Isolated V2 preview packaging step passed; this workflow step does not deploy the site. |
| Preview SEO isolation | SOURCE PASS | V3 preview has `noindex,follow`, no canonical claim and no production hreflang alternates; it is not included in the production sitemap. |
| Security source review | PASS WITH LIMITS | Shared language JavaScript bundles were reviewed for `eval`, `new Function`, `document.write` and remote fetch/XHR/WebSocket patterns; none were found. This is not a penetration test. |
| Translation structure | STRUCTURE PASS; HUMAN REVIEW PENDING | English, Hindi, Odia, Bengali, Tamil, Telugu, Marathi and Gujarati dictionaries are present. Native-speaker review is still required. |
| Responsive/accessibility source review | SOURCE PASS; DEVICE TEST PENDING | Preview source includes viewport metadata, responsive breakpoints, skip link, main landmark, visible focus styling, reduced-motion handling, mobile menu and language selector. Real-device, keyboard-only, screen-reader and contrast checks remain outstanding. |
| Contact workflow | DISCLOSED / NOT BACKEND CONNECTED | The form prepares a message for the visitor to share or copy. It does not submit to a server or store submissions. |
| Integration branch / production | CANDIDATE ONLY / NOT RELEASED | Candidate root links to V2 Services/Products, retains `/v2/`, and retains all seven localized V1 routes. Production `main` remains unchanged. PR #4 is open, draft and unmerged. |

## Unified scope delivered

- V1 language selection and seven localized landing routes retained: Hindi, Odia, Bengali, Tamil, Telugu, Marathi and Gujarati.
- V2 detailed Services and Products pages connected from the unified root.
- V2 homepage retained at `/v2/` for compatibility.
- V3 responsive visual system used for the unified candidate root.
- Separate V3 preview retained at `/v3-preview.html`.
- Product status and browser-only contact form limitations remain disclosed.

## Remaining hands-on release checks

1. Test the candidate root, V2 homepage, Services/Products pages and all seven localized routes on a real Android phone at narrow and wide widths.
2. Test mobile menu, language selector, footer/legal links, 404 and browser-back navigation.
3. Test keyboard focus order, skip link, form labels, screen-reader announcements and contrast.
4. Obtain fluent human proofreading for all seven non-English languages.
5. After release approval and merge, verify GitHub Pages deployment and every public URL.

## Release decision

Automated repository checks passed on PR run #108 for the current branch head `708215cda67336ac5836cf4bfd19920deb429292`. All eight workflow steps completed successfully: setup, checkout, Python setup, HTML/local-link/sitemap validation, V2/language validation, V2 JavaScript syntax, general JavaScript syntax and isolated preview packaging.

Manual device, accessibility and native-language checks have not been completed. They cannot be truthfully marked passed by an automated workflow. Therefore PR #4 remains draft and unmerged, and production `main` remains unchanged until those release checks and approval are complete.

## Product truth

This static-site release does not include a production AI backend, user account system, payment system, customer database or server-side contact form. Do not claim these capabilities as live.
