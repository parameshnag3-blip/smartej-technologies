#!/usr/bin/env python3
"""Validate the isolated V2 static preview without changing V1."""
from html.parser import HTMLParser
from pathlib import Path
import sys
import re

ROOT = Path(__file__).resolve().parents[1]
PAGES = ["v2/index.html", "v2/services.html", "v2/products.html"]
LOCALES = ("en", "hi", "or", "bn", "ta", "te", "mr", "gu")

class Audit(HTMLParser):
    def __init__(self):
        super().__init__()
        self.h1 = 0
        self.lang = False
        self.links = []
        self.selectors = 0
        self.translation_keys = []
        self.ids = []
        self.images_missing_alt = 0
        self.external_blank_missing_rel = 0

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
        if a.get("id"):
            self.ids.append(a["id"])
        if tag == "img" and "alt" not in a:
            self.images_missing_alt += 1
        if tag == "a" and a.get("target") == "_blank":
            rel = set((a.get("rel") or "").lower().split())
            if not {"noopener", "noreferrer"}.issubset(rel):
                self.external_blank_missing_rel += 1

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
    if not audit.translation_keys:
        errors.append(f"{name}: no translated page content markers found")
    duplicates = sorted({item for item in audit.ids if audit.ids.count(item) > 1})
    if duplicates:
        errors.append(f"{name}: duplicate HTML id(s): {', '.join(duplicates)}")
    if audit.images_missing_alt:
        errors.append(f"{name}: {audit.images_missing_alt} image(s) missing alt text")
    if audit.external_blank_missing_rel:
        errors.append(f"{name}: external target=_blank link missing noopener noreferrer")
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
    for locale in LOCALES:
        if locale + ":" not in source:
            errors.append(f"Translation dictionary missing locale {locale}")
    for name in PAGES:
        page_path = ROOT / name
        if not page_path.is_file():
            continue
        page_audit = Audit()
        page_audit.feed(page_path.read_text(encoding="utf-8"))
        for key in sorted(set(page_audit.translation_keys)):
            key_pattern = r'(?<![A-Za-z0-9_$])(?:"' + re.escape(key) + r'"|' + re.escape(key) + r')\s*:'
            count = len(re.findall(key_pattern, source))
            if count < len(LOCALES):
                errors.append(f"{name}: translation key {key} has {count}/{len(LOCALES)} locale definitions")

for name in ("v2/services.html", "v2/products.html"):
    path = ROOT / name
    source = path.read_text(encoding="utf-8") if path.is_file() else ""
    if "assets/i18n.js" not in source:
        errors.append(f"{name}: shared translation script is not loaded")

if errors:
    print("\n".join("FAIL: " + item for item in errors))
    sys.exit(1)
print(f"PASS: checked {len(PAGES)} V2 pages, duplicate IDs, image alt text, safe external links, local references and {len(LOCALES)} locale keys")
