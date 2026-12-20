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

- `SMARTEJ_BUSINESS_AI_v1-1.html` is a standalone front-end demonstration for customer, order, sales, inventory, invoice, report and workflow concepts.
- [Open the Business AI prototype](https://parameshnag3-blip.github.io/smartej-technologies/SMARTEJ_BUSINESS_AI_v1-1.html).
- It stores records in this browser only and uses sample data. It has no secure login, cloud database, real AI model, payment gateway, GST integration or automatic messaging. Only navigation labels are translated; most content remains English. Do not use it for real customer data or transactions.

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
