# SMARTEJ TECHNOLOGIES

Official static website repository for SMARTEJ TECHNOLOGIES.

## Live website

https://parameshnag3-blip.github.io/smartej-technologies/

## Company strategy

- `COMPANY_BLUEPRINT.md` records the company vision, planned divisions, product strategy, quality principles, business-model hypotheses and staged 90-day execution plan. It distinguishes current prototypes from planned capabilities.

## Website pages

- `index.html` — English homepage
- `hi/`, `or/`, `bn/`, `ta/`, `te/`, `mr/`, `gu/` — translated homepages
- `privacy.html` — website privacy information
- `terms.html` — website terms
- `404.html` — not-found page

## Admin Console

- `v2/admin-preview.html` is a public, static visual preview only; it has no login, backend, database or live data. Do not enter credentials or customer information.
- `ADMIN_SYSTEM_ARCHITECTURE.md` defines the planned roles, modules, data model, security requirements and staged implementation gates for a future secure admin system.

## Business Suite

- `v2/products.html` is the browser-based Business Suite with a dashboard, GST calculator, invoice and billing, stock manager, income and expenses, reports, and Profit Planner. Saved invoices and income/expense transactions support editing and deletion; invoice changes update only their explicitly linked income record. Stock Manager records opening quantities, manual quantity adjustments and item removals in a movement history. JSON backups include invoices, stock, stock movement history, transactions and customers. The Profit Planner estimates contribution margin, break-even units, monthly profit and units required for a target profit.
- [Open the Business Suite](https://parameshnag3-blip.github.io/smartej-technologies/v2/products.html). The English and seven translated homepages link directly to this page from the SMARTEJ BUSINESS product card.
- Business records are stored in the current browser only; planner scenarios are not saved. It has no secure login, cloud database, production AI model, payment gateway, GST filing integration or automatic messaging. Language translations are limited. Use sample or non-sensitive test data only; do not rely on it for real accounting, tax, investment or business decisions. Planner outputs are estimates and exclude taxes, GST, financing costs, owner salary and demand variability. The separate `SMARTEJ_BUSINESS_AI_v1-1.html` file remains an experimental front-end demonstration.

## Assets and maintenance

- `assets/js/` — external JavaScript files used by the homepages
- `favicon.svg` — website icon
- `robots.txt` and `sitemap.xml` — search-engine discovery files
- `scripts/check_site.py` — checks required pages, metadata, local links and sitemap structure
- `.github/workflows/site-check.yml` — automatically runs the static checks and JavaScript syntax checks on pushes and pull requests to `main`

## Run checks locally

Requires Python 3 and Node.js. Run the same static page, localization, release-safeguard and JavaScript checks used by the repository workflow:

```bash
python scripts/check_site.py
python scripts/check_v1_homepage.py
python scripts/check_v2.py
node --check v2/assets/i18n.js
node --check v2/assets/business-suite-i18n.js
for file in assets/js/*.js; do node --check "$file"; done
```

The GitHub Actions workflow also extracts the inline JavaScript from `v2/products.html` and runs `node --check` on it. These checks validate source structure and syntax; they do not replace manual browser/mobile testing, accessibility review, real-world workflow testing, or a security assessment.

## Important project status

This repository currently hosts a static information website. Product descriptions may include concepts or work in progress; this site does not itself provide a live software product, account system, payment service or server-side contact-form backend.

The contact form prepares message content in the visitor's browser. It does not submit messages to a website server.

## Publishing

The website is published through GitHub Pages from the repository's configured publishing source. Changes merged or pushed to `main` may trigger a Pages deployment. Check the repository's **Actions** tab for the actual deployment result.

## Search indexing

The repository includes a sitemap and robots file. These help search engines discover pages, but do not guarantee that any page will be indexed or shown in search results.

## V3 integration

- `V3_INTEGRATION_PLAN.md` records the V1 + V2 integration scope, safeguards, phases and release checks.
- V3 work will preserve existing URLs and localized pages; no V1/V2 content is removed as part of planning.

## Secure backend planning

The following documents define the proposed future admin backend. They are planning specifications only; no live backend, login or production database is currently deployed.

- `docs/SECURE_BACKEND_PROVIDER_EVALUATION.md` — Supabase/Firebase comparison, provisional provider recommendation and India data-location considerations.
- `docs/ADMIN_DATA_SCHEMA_AND_AUTHORIZATION.md` — proposed admin data entities, role permissions, RLS policy intent and security test cases.
- `docs/SUPABASE_DEVELOPMENT_POC_RUNBOOK.md` — guarded development-only setup checklist, secret handling, synthetic-data scope and stop conditions.

Do not add real customer data or credentials to this repository. The development proof-of-concept requires explicit project approval and security checks before setup.
