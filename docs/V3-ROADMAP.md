# SMARTEJ TECHNOLOGIES — V3 Development Roadmap

**Status:** Planning / development only  
**Base:** V2 development branch  
**Branch:** `v3-development`  
**Release rule:** Do not publish, merge into the production branch, or replace V1/V2 without the founder's explicit permission.

## Version boundaries
- V1 remains frozen and unchanged on `main`.
- V2 remains separate on `v2-development`; it is not merged into V1.
- V3 is developed independently on `v3-development`, starting from the latest V2 development snapshot.

## V3 objective
Turn the existing multilingual company website into a more complete, trustworthy, mobile-first company presence while preserving working V2 functionality and keeping all claims accurate.

## Work packages

### 1. Baseline and regression protection
- Record the V2 baseline and compare V3 changes against it.
- Check all existing pages, navigation, language selector, and responsive layouts before changing shared components.
- Keep a clear change log and make small, reversible commits.

### 2. Content and trust
- Review company introduction, mission, services, products/projects, roadmap, and contact information.
- Clearly label each offering as Concept, Prototype, Beta, or Live.
- Do not claim customers, partnerships, certifications, live AI systems, or operational capabilities unless verified by the founder.

### 3. Multilingual quality
- Audit all eight supported languages page by page.
- Check completeness, meaning, consistency, grammar, and language switching.
- Ensure translated navigation, buttons, metadata, and accessibility labels are included.

### 4. Mobile experience and accessibility
- Test narrow Android screens, menu behavior, touch target sizes, text wrapping, contrast, keyboard navigation, and visible focus.
- Add semantic headings, descriptive link text, image alternatives, and accessible form labels where applicable.

### 5. Performance and technical quality
- Check page weight, image sizing, CSS/JavaScript loading, console errors, and broken internal links.
- Add or improve metadata, canonical URLs, sitemap/robots configuration, and structured data only where accurate.
- Do not add analytics, trackers, paid services, or external integrations without approval.

### 6. Contact and security readiness
- Review contact pathways and form behavior.
- Never display fake submission success or imply a message was delivered unless a working backend confirms it.
- Do not place secrets, API keys, or personal data in client-side code.

## Acceptance checklist
- [ ] V1 production branch unchanged.
- [ ] V2 development branch unchanged by V3 work.
- [ ] All V3 pages load and internal links work.
- [ ] All eight languages reviewed across every page.
- [ ] Mobile layout checked on common Android viewport sizes.
- [ ] Accessibility and keyboard checks completed.
- [ ] No browser-console errors or broken assets.
- [ ] SEO metadata and sitemap checked.
- [ ] Every product/service status and company claim is truthful.
- [ ] Founder reviews the result and explicitly authorizes any release.

## Immediate next step
Inspect the V2 source tree and establish a V3 baseline audit before implementing visual or functional changes.
