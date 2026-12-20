# SMARTEJ TECHNOLOGIES — V2 Development Plan

## Status
- V1 remains on `main` and is not modified by this V2 work.
- V2 website release is merged into `main` through pull request #1.
- Public V2 pages are located under `v2/` and are included in the GitHub Pages site.
- V1 homepage and language pages remain preserved.

## Product direction
Build a professional company website that presents the venture accurately, makes products and services discoverable, and provides a trustworthy path for business enquiries. Preserve V1's existing language pages and SEO foundations during migration.

## Phases
1. Foundation: branch isolation, V2 homepage structure, responsive navigation and clear prototype disclosures.
2. Company content: About, Services, Products, Innovation/Projects, Contact, Careers (only when real openings exist).
3. Product pages: individual product pages with status labels (Concept, Prototype, Beta, Live).
4. AI capability: integrate a real model only after selecting a provider, securing keys server-side, adding privacy disclosures, rate limits and error handling.
5. Enquiry workflow: configure a real contact destination or secure form backend; do not show a non-working form.
6. Localization: carry forward English, Hindi, Odia, Bengali, Tamil, Telugu, Marathi and Gujarati with reviewed translations and language metadata.
7. Quality: accessibility, mobile/tablet/desktop checks, performance, security headers, metadata, sitemap, robots and broken-link checks.
8. Release: merged to `main` after automated checks passed. Verify the published pages and submit the V2 sitemap in Search Console.

## Constraints and safeguards
- Keep V1 untouched.
- No fabricated company address, phone, email, customers, certifications, revenue or job openings.
- Do not label prototype features as live.
- Never expose API keys in browser JavaScript.
- Prefer free-tier tools initially; document any paid dependency before adopting it.
- The V2 website currently uses placeholder contact messaging; configure and test a real official contact channel before accepting business enquiries.
