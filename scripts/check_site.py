#!/usr/bin/env python3
"""Lightweight checks for the static SMARTEJ TECHNOLOGIES website."""
from html.parser import HTMLParser
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
PAGES = [
    "index.html", "v3-preview.html", "hi/index.html", "or/index.html", "bn/index.html",
    "ta/index.html", "te/index.html", "mr/index.html", "gu/index.html",
    "privacy.html", "terms.html", "404.html", "v2/product-portfolio.html", "v2/services.html", "or/services.html",
]
BASE = "https://parameshnag3-blip.github.io/smartej-technologies/"

class PageParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.links = []
        self.h1 = 0
        self.inline_js = 0
        self.lang = None
        self.meta = []
        self.translation_keys = []
    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "html":
            self.lang = attrs.get("lang")
        if tag == "h1":
            self.h1 += 1
        if tag in ("a", "link") and attrs.get("href"):
            self.links.append(attrs["href"])
        if tag in ("script", "img") and attrs.get("src"):
            self.links.append(attrs["src"])
        if tag == "script" and not attrs.get("src") and attrs.get("type") != "application/ld+json":
            self.inline_js += 1
        if "data-i" in attrs:
            self.translation_keys.append(attrs["data-i"])
        if "data-i-aria" in attrs:
            self.translation_keys.append(attrs["data-i-aria"])
        if tag == "meta":
            self.meta.append(attrs)

errors = []
for relative in PAGES:
    path = ROOT / relative
    if not path.is_file():
        errors.append(f"Missing page: {relative}")
        continue
    source = path.read_text(encoding="utf-8")
    parser = PageParser()
    parser.feed(source)
    if parser.lang and relative not in ("404.html", "v3-preview.html"):
        script_name = "main.js" if parser.lang == "en" else f"{parser.lang}.js"
        script_path = ROOT / "assets" / "js" / script_name
        if not script_path.is_file():
            errors.append(f"{relative}: missing language script {script_path.relative_to(ROOT)}")
        else:
            script_source = script_path.read_text(encoding="utf-8")
            dictionary_keys = set(re.findall(r"\b([A-Za-z][A-Za-z0-9]*):", script_source))
            for key in sorted(set(parser.translation_keys) - dictionary_keys):
                errors.append(f"{relative}: missing translation dictionary key {key}")
    if not parser.lang:
        errors.append(f"{relative}: missing html lang")
    if not re.search(r"<title>\s*.+?\s*</title>", source, re.I | re.S):
        errors.append(f"{relative}: missing title")
    if not re.search(r"""<meta[^>]+name=["']description["']""", source, re.I):
        errors.append(f"{relative}: missing meta description")
    is_root_redirect = relative == "index.html" and 'http-equiv="refresh"' in source and "url=./v2/" in source
    if relative == "v3-preview.html":
        robots = re.search(r"""<meta[^>]+name=["']robots["'][^>]+content=["']([^"']+)["']""", source, re.I)
        if not robots or "noindex" not in robots.group(1).lower():
            errors.append("v3-preview.html: isolated preview must be noindex")
        if re.search(r"""<link[^>]+rel=["']canonical["']""", source, re.I):
            errors.append("v3-preview.html: isolated preview must not claim a production canonical URL")
        if re.search(r"""<link[^>]+rel=["']alternate"[^>]+hreflang=""", source, re.I):
            errors.append("v3-preview.html: isolated preview must not publish production hreflang alternates")
    if relative != "404.html" and not is_root_redirect and relative != "v3-preview.html":
        if parser.h1 != 1:
            errors.append(f"{relative}: expected exactly one h1, found {parser.h1}")
        canonical = re.search(r"""<link[^>]+rel=["']canonical["'][^>]+href=["']([^"']+)["']""", source, re.I)
        if not canonical:
            errors.append(f"{relative}: missing canonical URL")
        elif not canonical.group(1).startswith(BASE):
            errors.append(f"{relative}: canonical URL is outside the expected website")
        if relative in ("hi/index.html", "or/index.html", "bn/index.html",
                        "ta/index.html", "te/index.html", "mr/index.html", "gu/index.html"):
            locale = re.search(r"""property=["']og:locale["']\s+content=["']([^"']+)["']""", source, re.I)
            expected_locale = f"{parser.lang}_IN"
            if not locale or locale.group(1) != expected_locale:
                errors.append(f"{relative}: expected Open Graph locale {expected_locale}")
            if source.lower().count('property="og:locale:alternate"') != 7:
                errors.append(f"{relative}: expected seven alternate Open Graph locales")
            if source.lower().count('rel="alternate" hreflang=') != 9:
                errors.append(f"{relative}: expected eight language alternates and x-default")
    if parser.inline_js:
        errors.append(f"{relative}: found {parser.inline_js} inline executable script(s)")
    for meta in parser.meta:
        if meta.get("http-equiv", "").lower() == "content-security-policy":
            policy = meta.get("content", "")
            script_policy = policy.split("script-src", 1)[-1].split(";", 1)[0]
            if "unsafe-inline" in script_policy:
                errors.append(f"{relative}: script-src allows unsafe-inline")
    for href in parser.links:
        if not href or href.startswith(("#", "https://", "http://", "mailto:", "tel:", "data:", "//")):
            continue
        target = href.split("#", 1)[0].split("?", 1)[0]
        if not target:
            continue
        resolved = (path.parent / target).resolve()
        if target.endswith("/") or resolved.is_dir():
            resolved = resolved / "index.html"
        if not resolved.exists():
            errors.append(f"{relative}: broken local link {href}")

try:
    sitemap = ET.parse(ROOT / "sitemap.xml").getroot()
    ns = {"sm": "http://www.sitemaps.org/schemas/sitemap/0.9"}
    locations = [node.text for node in sitemap.findall("sm:url/sm:loc", ns)]
    if len(locations) != 13:
        errors.append(f"sitemap.xml: expected 13 URLs, found {len(locations)}")
    if len(locations) != len(set(locations)):
        errors.append("sitemap.xml: duplicate URLs")
    expected_urls = {
        BASE, *(BASE + code + "/" for code in ("hi", "or", "bn", "ta", "te", "mr", "gu")),
        BASE + "privacy.html", BASE + "terms.html", BASE + "v2/product-portfolio.html", BASE + "v2/services.html", BASE + "or/services.html",
    }
    if set(locations) != expected_urls:
        errors.append("sitemap.xml: expected eight language homepages, legal pages, English product portfolio, English services page and Odia services page")
    for url in locations:
        if not url or not url.startswith(BASE):
            errors.append(f"sitemap.xml: unexpected URL {url}")
    robots = (ROOT / "robots.txt").read_text(encoding="utf-8")
    if f"Sitemap: {BASE}sitemap.xml" not in robots:
        errors.append("robots.txt: sitemap declaration is missing or incorrect")
except Exception as exc:
    errors.append(f"sitemap.xml: invalid XML ({exc})")


# Check the browser-only Profit Planner and its core calculation safeguards.
BUSINESS_SUITE = ROOT / "v2" / "products.html"
if not BUSINESS_SUITE.is_file():
    errors.append("Missing Business Suite page: v2/products.html")
else:
    suite_source = BUSINESS_SUITE.read_text(encoding="utf-8")
    required_profit_planner = {
        "navigation entry": 'data-page="profitplanner"',
        "planner section": 'id="profitplanner"',
        "unit contribution calculation": "const contribution=price-cost",
        "break-even calculation": "Math.ceil(fixed/contribution)",
        "target-profit units calculation": "Math.ceil((fixed+target)/contribution)",
        "non-positive contribution guard": "contribution<=0",
        "planning disclosure": "It does not account for GST, tax, loan interest",
        "spreadsheet formula injection guard": "function csvCell(value)",
        "CSV formula prefix detection": "[=+\\-@]",
        "UTF-8 CSV BOM": "let csv='\\ufeff'",
    }
    for label, marker in required_profit_planner.items():
        if marker not in suite_source:
            errors.append(f"Business Suite: missing Profit Planner {label}")

# Check the separately hosted Business AI front-end prototype and its limitations.
APP = ROOT / 'SMARTEJ_BUSINESS_AI_v1-1.html'
if not APP.is_file():
    errors.append('Missing Business AI prototype: SMARTEJ_BUSINESS_AI_v1-1.html')
else:
    app_source = APP.read_text(encoding='utf-8')
    required = {
        'title': r'<title>\s*SMARTEJ BUSINESS AI',
        'mobile viewport': r'name=[\"\']viewport[\"\']',
        'responsive mobile CSS': r'@media\s*\(max-width:',
        'browser-local storage': r'localStorage',
        'AI limitation disclosure': r'not connected to an AI model',
        'login limitation disclosure': r'secure login',
        'payment limitation disclosure': r'payment gateway',
    }
    for label, pattern in required.items():
        if not re.search(pattern, app_source, re.I):
            errors.append(f'Business AI prototype: missing {label} or disclosure')
    if re.search(r'>\s*Live data\s*<', app_source, re.I):
        errors.append('Business AI prototype: browser-local sample data must not be labelled live data')

if errors:
    print("\n".join("FAIL: " + error for error in errors))
    sys.exit(1)
print(f"PASS: checked {len(PAGES)} HTML pages and sitemap.xml")
