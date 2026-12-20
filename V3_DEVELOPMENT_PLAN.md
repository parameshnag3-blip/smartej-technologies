# SMARTEJ TECHNOLOGIES — V3 Development Plan

**Branch:** `v3-development`  
**Base:** V2 development snapshot  
**Release status:** Not live; no production promotion is authorized.

## Goal
Advance the V2 company website into a more trustworthy, accessible, discoverable and performance-conscious business platform while preserving the existing eight-language experience.

## Work order
1. Baseline inventory of pages, language routes, links, metadata, assets and existing automated checks.
2. Security and privacy review: external resources, forms, scripts, contact-data exposure, policy consistency, and limits of static GitHub Pages hosting.
3. SEO review: unique titles/descriptions, canonical and hreflang tags, Open Graph, sitemap/robots and structured data limited to verifiable facts.
4. Mobile performance: asset sizes, duplicate CSS/JS, loading behavior, responsive layout and reduced-motion support.
5. Accessibility and navigation: keyboard use, focus, contrast, landmarks, labels, language switching and 404 recovery.
6. Content credibility: clearly label Concept / Prototype / Beta / Live; do not invent customers, capabilities, addresses, contact details, certifications or metrics.
7. Quality gates: automated HTML/link/translation checks plus documented manual mobile and keyboard checks.

## Safeguards
- Keep `main` (V1) and `v2-development` unchanged.
- Make all V3 changes only on `v3-development`.
- Keep hosting static and free unless a paid dependency is explicitly reviewed first.
- Never put API keys or secrets in browser-side code.
- Do not deploy or merge to production without the founder's explicit approval.

## First milestone
Complete a reproducible baseline audit and add V3 checks before changing customer-facing pages. Record findings and test evidence in `docs/V3_BASELINE_AUDIT.md`.
