#!/usr/bin/env python3
"""Validate the isolated V2 static preview without changing V1."""
from html.parser import HTMLParser
from pathlib import Path
import sys
import re

ROOT = Path(__file__).resolve().parents[1]
PAGES = ["v2/index.html", "v2/services.html", "v2/products.html"]

class Audit(HTMLParser):
    def __init__(self):
        super().__init__()
        self.h1 = 0
        self.lang = False
        self.links = []
        self.selectors = 0
        self.translation_keys = []
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if tag == "html":
            self.lang = bool(a.get("lang"))
        if tag == "h1":
            self.h1 += 1
        if tag in ("a", "link") and a.get("href"):
            self.links.append(a["href"])
        if tag in ("script", "img") and a.get("src"):
            self.links.append(a["src"])
        if tag == "select" and a.get("id") == "language":
            self.selectors += 1
        if a.get("data-i18n"):
            self.translation_keys.append(a["data-i18n"])

errors = []
for name in PAGES:
    path = ROOT / name
    if not path.is_file():
        errors.append(f"Missing V2 page: {name}")
        continue
    source = path.read_text(encoding="utf-8")
    audit = Audit()
    audit.feed(source)
    if not audit.lang:
        errors.append(f"{name}: missing html lang")
    if audit.h1 != 1:
        errors.append(f"{name}: expected one h1, found {audit.h1}")
    if "<title>" not in source.lower():
        errors.append(f"{name}: missing title")
    if 'name="viewport"' not in source.lower():
        errors.append(f"{name}: missing mobile viewport")
    if audit.selectors != 1:
        errors.append(f"{name}: expected one language selector, found {audit.selectors}")
    if 'class="skip-link"' not in source or 'id="main-content"' not in source:
        errors.append(f"{name}: missing keyboard skip link or main-content target")
    if 'href="mailto:"' in source:
        errors.append(f"{name}: empty mailto link must not be clickable")
    if name in ("v2/index.html", "v2/services.html", "v2/products.html") and not audit.translation_keys:
        errors.append(f"{name}: no translated page content markers found")
    for href in audit.links:
        if href.startswith(("#", "https://", "http://", "mailto:", "tel:", "data:", "//")):
            continue
        target = href.split("#", 1)[0].split("?", 1)[0]
        if not target:
            continue
        resolved = (path.parent / target).resolve()
        if target.endswith("/") or resolved.is_dir():
            resolved = resolved / "index.html"
        if not resolved.exists():
            errors.append(f"{name}: broken local reference {href}")

js = ROOT / "v2/assets/i18n.js"
if not js.is_file():
    errors.append("Missing V2 translation script")
else:
    source = js.read_text(encoding="utf-8")
    for locale in ("en", "hi", "or", "bn", "ta", "te", "mr", "gu"):
        if locale + ":" not in source:
            errors.append(f"Translation dictionary missing locale {locale}")
    for page_name in ("v2/index.html", "v2/services.html", "v2/products.html"):
        page_path = ROOT / page_name
        if page_path.is_file():
            page_audit = Audit()
            page_audit.feed(page_path.read_text(encoding="utf-8"))
            for key in page_audit.translation_keys:
                # Keys may use quoted or unquoted JavaScript object syntax.
                key_pattern = r'(?<![A-Za-z0-9_$])(?:"' + re.escape(key) + r'"|' + re.escape(key) + r')\s*:'
                if len(re.findall(key_pattern, source)) < 8:
                    errors.append(f"{page_name}: translation key {key} is not defined for all 8 languages")

for name in ("v2/services.html", "v2/products.html"):
    source = (ROOT / name).read_text(encoding="utf-8") if (ROOT / name).is_file() else ""
    if "assets/i18n.js" not in source:
        errors.append(f"{name}: shared translation script is not loaded")

if errors:
    print("\n".join("FAIL: " + item for item in errors))
    sys.exit(1)
print(f"PASS: checked {len(PAGES)} V2 pages, local references, language selectors and translation dictionary")
