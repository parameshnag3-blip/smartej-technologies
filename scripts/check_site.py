#!/usr/bin/env python3
"""Lightweight checks for the static SMARTEJ TECHNOLOGIES website."""
from html.parser import HTMLParser
from pathlib import Path
import re
import sys
import xml.etree.ElementTree as ET

ROOT = Path(__file__).resolve().parents[1]
PAGES = [
    "index.html", "hi/index.html", "or/index.html", "bn/index.html",
    "ta/index.html", "te/index.html", "mr/index.html", "gu/index.html",
    "privacy.html", "terms.html", "404.html",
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
    if not parser.lang:
        errors.append(f"{relative}: missing html lang")
    if not re.search(r"<title>\s*.+?\s*</title>", source, re.I | re.S):
        errors.append(f"{relative}: missing title")
    if not re.search(r"""<meta[^>]+name=["']description["']""", source, re.I):
        errors.append(f"{relative}: missing meta description")
    if relative != "404.html":
        if parser.h1 != 1:
            errors.append(f"{relative}: expected exactly one h1, found {parser.h1}")
        if not re.search(r"""rel=["']canonical["']""", source, re.I):
            errors.append(f"{relative}: missing canonical URL")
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
    if len(locations) != 10:
        errors.append(f"sitemap.xml: expected 10 URLs, found {len(locations)}")
    if len(locations) != len(set(locations)):
        errors.append("sitemap.xml: duplicate URLs")
    for url in locations:
        if not url or not url.startswith(BASE):
            errors.append(f"sitemap.xml: unexpected URL {url}")
except Exception as exc:
    errors.append(f"sitemap.xml: invalid XML ({exc})")

if errors:
    print("\n".join("FAIL: " + error for error in errors))
    sys.exit(1)
print(f"PASS: checked {len(PAGES)} HTML pages and sitemap.xml")
