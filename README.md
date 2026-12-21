# SMARTEJ TECHNOLOGIES

Official static website repository for SMARTEJ TECHNOLOGIES.

## Live website

https://parameshnag3-blip.github.io/smartej-technologies/

## Website pages

- `index.html` — English homepage
- `hi/`, `or/`, `bn/`, `ta/`, `te/`, `mr/`, `gu/` — translated homepages
- `privacy.html` — website privacy information
- `terms.html` — website terms
- `404.html` — not-found page

## Business AI prototype

- `SMARTEJ_BUSINESS_AI_v1-1.html` is a standalone, browser-based Business Suite prototype covering customer, order, sales, inventory, invoice, reports, workflow and a Profit Planner. The Profit Planner estimates contribution margin, break-even units, monthly profit and units required for a target profit.
- [Open the Business AI prototype](https://parameshnag3-blip.github.io/smartej-technologies/SMARTEJ_BUSINESS_AI_v1-1.html). The English and seven translated homepages link directly to this prototype from the SMARTEJ BUSINESS product card.
- Business records are stored in the current browser only; planner scenarios are not saved. It has no secure login, cloud database, production AI model, payment gateway, GST filing integration or automatic messaging. Most workspace content remains English. Use sample or non-sensitive test data only; do not rely on it for real accounting, tax, investment or business decisions. Planner outputs are estimates and exclude taxes, GST, financing costs, owner salary and demand variability.

## Assets and maintenance

- `assets/js/` — external JavaScript files used by the homepages
- `favicon.svg` — website icon
- `robots.txt` and `sitemap.xml` — search-engine discovery files
- `scripts/check_site.py` — checks required pages, metadata, local links and sitemap structure
- `.github/workflows/site-check.yml` — automatically runs the static checks and JavaScript syntax checks on pushes and pull requests to `main`

## Run checks locally

Requires Python 3 and Node.js:

```bash
python scripts/check_site.py
for file in assets/js/*.js; do node --check "$file"; done
```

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
