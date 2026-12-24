#!/usr/bin/env python3
"""Focused automated QA for the V1 public homepage."""
from html.parser import HTMLParser
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
html = (ROOT / "index.html").read_text(encoding="utf-8")
js = (ROOT / "assets/js/main.js").read_text(encoding="utf-8")
errors = []

class HomeParser(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = set()
        self.all_ids = []
        self.nav_hash_links = []
        self.h1 = 0
        self.products = []
        self.external_scripts = []
        self.form_ids = set()
        self.menu_button = None
    def handle_starttag(self, tag, attrs):
        a = dict(attrs)
        if a.get("id"):
            self.ids.add(a["id"])
            self.all_ids.append(a["id"])
        if tag == "h1":
            self.h1 += 1
        if tag == "a" and a.get("href", "").startswith("#"):
            self.nav_hash_links.append(a["href"][1:])
        if tag == "article" and "product-card" in a.get("class", "").split():
            self.products.append(a.get("class"))
        if tag == "script" and a.get("src"):
            self.external_scripts.append(a["src"])
        if tag == "form":
            self.form_ids.add(a.get("id"))
        if tag == "button" and a.get("id") == "menuBtn":
            self.menu_button = a

p = HomeParser()
p.feed(html)

def require(condition, message):
    if not condition:
        errors.append(message)

require(p.h1 == 1, f"homepage must have exactly one H1 (found {p.h1})")
require("mainContent" in p.ids, "skip link/main content target is missing")
require("mainNav" in p.ids and "menuBtn" in p.ids, "mobile navigation controls are missing")
require(p.menu_button and p.menu_button.get("aria-controls") == "mainNav", "mobile menu must expose aria-controls")
require("aria-expanded" in (p.menu_button or {}), "mobile menu must expose aria-expanded")
require("contactForm" in p.form_ids, "contact form is missing")
require(len(p.products) == 4, f"expected four product cards (found {len(p.products)})")
require(all(target in p.ids for target in p.nav_hash_links), "one or more in-page links point to missing IDs")
require(p.external_scripts == ["./assets/js/main.js?v=20261221-enfix"], "homepage should load only its local main script")
require("prefers-reduced-motion:reduce" in html, "reduced-motion support is missing")
require("@media(max-width:700px)" in html, "mobile layout breakpoint is missing")
require("script-src 'self'" in html, "CSP must restrict executable scripts to the same origin")
require("unsafe-inline" not in html.split("script-src", 1)[-1].split(";", 1)[0], "CSP must not allow inline scripts")
require("navigator.share" in js and "navigator.clipboard.writeText" in js, "contact form share/copy fallback is missing")
require('document.execCommand("copy")' in js, "legacy clipboard fallback is missing")
require("localStorage.setItem(\"smartej-language\"" in js, "language preference persistence is missing")
require('window.location.href=target' in js, "language selector navigation is missing")
require("form.reset()" in js, "contact form should clear after a successful share/copy")
require(len(p.all_ids) == len(set(p.all_ids)), "homepage contains duplicate HTML IDs")
require("e.key===\"Escape\"" in js and "setMenuOpen(false,true)" in js, "Escape should close mobile navigation and restore focus")
require("window.addEventListener(\"resize\"" in js and "window.innerWidth>700" in js, "mobile navigation should reset when returning to desktop width")
require("this website does not store submissions" in html.lower(), "contact form privacy disclosure is missing")
require("In development" in html and "Research stage" in html, "product readiness labels are missing")

if errors:
    print("\n".join("FAIL: " + item for item in errors))
    sys.exit(1)
print("PASS: V1 homepage structure, mobile navigation, product cards, language, contact privacy/fallback, CSP and accessibility hooks")
