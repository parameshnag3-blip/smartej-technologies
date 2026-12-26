#!/usr/bin/env python3
"""Validate the isolated V2 static preview without changing V1."""
from html.parser import HTMLParser
from pathlib import Path
import sys
import re

ROOT = Path(__file__).resolve().parents[1]
PAGES = ["v2/index.html", "v2/services.html", "v2/products.html"]
LEGAL_PAGES = ["v2/privacy.html", "v2/terms.html"]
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
    if 'rel="canonical"' not in source.lower():
        errors.append(f"{name}: missing canonical URL")
    if 'property="og:title"' not in source.lower():
        errors.append(f"{name}: missing Open Graph title")
    if 'name="twitter:card"' not in source.lower():
        errors.append(f"{name}: missing Twitter card metadata")
    if audit.selectors != 1:
        errors.append(f"{name}: expected one language selector, found {audit.selectors}")
    selector_match = re.search(r'<select\b[^>]*id="language"[^>]*>(.*?)</select>', source, re.I | re.S)
    if not selector_match:
        errors.append(f"{name}: could not parse language selector options")
    else:
        option_values = set(re.findall(r'<option\b[^>]*value="([^"]+)"', selector_match.group(1), re.I))
        missing_locales = sorted(set(LOCALES) - option_values)
        if missing_locales:
            errors.append(f"{name}: language selector missing locale(s): {', '.join(missing_locales)}")
    if 'class="skip-link"' not in source or 'id="main-content"' not in source:
        errors.append(f"{name}: missing keyboard skip link or main-content target")
    if 'href="mailto:"' in source:
        errors.append(f"{name}: empty mailto link must not be clickable")
    if not audit.translation_keys:
        errors.append(f"{name}: no translated page content markers found")
    duplicates = sorted({item for item in audit.ids if audit.ids.count(item) > 1})
    if duplicates:
        errors.append(f"{name}: duplicate HTML id(s): {', '.join(duplicates)}")
    known_ids = set(audit.ids)
    for href in audit.links:
        if href.startswith("#") and href[1:] not in known_ids:
            errors.append(f"{name}: fragment link points to missing id {href}")
    if not re.search(r"@media\s*\(max-width\s*:", source, re.I):
        errors.append(f"{name}: missing mobile responsive CSS breakpoint")
    if not re.search(r"<main\b[^>]*id=[\"']main-content[\"']", source, re.I):
        errors.append(f"{name}: main content landmark is missing or not identifiable")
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
    for required in ("localStorage.getItem", "localStorage.setItem", "aria-expanded"):
        if required not in source:
            errors.append(f"V2 interaction script missing expected behavior: {required}")
    if "addEventListener('change'" not in source and 'addEventListener("change"' not in source:
        errors.append("V2 interaction script missing language change listener")
    if "classList.toggle('open'" not in source and 'classList.toggle("open"' not in source:
        errors.append("V2 interaction script missing mobile menu toggle")
    # Collect keys separately for each locale across the base, homepage and
    # subpage dictionaries. A raw occurrence count can hide a missing locale.
    locale_keys = {locale: set() for locale in LOCALES}
    locale_pattern = re.compile(r'(?:"(' + "|".join(LOCALES) + r')"|(' + "|".join(LOCALES) + r'))\s*:\s*\{([^{}]*)\}')
    for match in locale_pattern.finditer(source):
        locale = match.group(1) or match.group(2)
        body = match.group(3)
        locale_keys[locale].update(re.findall(r'(?:"([A-Za-z_$][\w$]*)"|([A-Za-z_$][\w$]*))\s*:', body))
    locale_keys = {locale: {a or b for a, b in keys} for locale, keys in locale_keys.items()}
    for locale in LOCALES:
        if not locale_keys[locale]:
            errors.append(f"Translation dictionary missing locale {locale}")
    for name in PAGES:
        page_path = ROOT / name
        if not page_path.is_file():
            continue
        page_audit = Audit()
        page_audit.feed(page_path.read_text(encoding="utf-8"))
        for key in sorted(set(page_audit.translation_keys)):
            missing = [locale for locale in LOCALES if key not in locale_keys[locale]]
            if missing:
                errors.append(f"{name}: translation key {key} missing from locale(s): {', '.join(missing)}")

for name in ("v2/services.html", "v2/products.html"):
    path = ROOT / name
    source = path.read_text(encoding="utf-8") if path.is_file() else ""
    if "assets/i18n.js" not in source:
        errors.append(f"{name}: shared translation script is not loaded")


# Legal pages have their own simpler audit; they are not part of the translated app UI.
for name in LEGAL_PAGES:
    path = ROOT / name
    if not path.is_file():
        errors.append(f"Missing V2 legal page: {name}")
        continue
    source = path.read_text(encoding="utf-8")
    audit = Audit()
    audit.feed(source)
    if not audit.lang or audit.h1 != 1:
        errors.append(f"{name}: missing language declaration or exactly one h1")
    if not re.search(r"<title>\s*.+?\s*</title>", source, re.I | re.S):
        errors.append(f"{name}: missing title")
    if 'name="description"' not in source.lower():
        errors.append(f"{name}: missing meta description")
    if 'rel="canonical"' not in source.lower():
        errors.append(f"{name}: missing canonical URL")
    for href in audit.links:
        if href.startswith(("#", "https://", "http://", "mailto:", "tel:", "data:", "//")):
            continue
        target = href.split("#", 1)[0].split("?", 1)[0]
        if target:
            resolved = (path.parent / target).resolve()
            if target.endswith("/") or resolved.is_dir():
                resolved = resolved / "index.html"
            if not resolved.exists():
                errors.append(f"{name}: broken local reference {href}")

# Validate the V2 sitemap against the actual preview pages and robots directives.
try:
    import xml.etree.ElementTree as ET
    sitemap_path = ROOT / "v2/sitemap.xml"
    sitemap_root = ET.parse(sitemap_path).getroot()
    ns = {"sm": "http://www.sitemaps.org/schemas/sitemap/0.9"}
    sitemap_urls = {node.text.strip() for node in sitemap_root.findall("sm:url/sm:loc", ns) if node.text}
    expected_urls = {
        "https://parameshnag3-blip.github.io/smartej-technologies/v2/",
        "https://parameshnag3-blip.github.io/smartej-technologies/v2/services.html",
        "https://parameshnag3-blip.github.io/smartej-technologies/v2/products.html",
        "https://parameshnag3-blip.github.io/smartej-technologies/v2/privacy.html",
        "https://parameshnag3-blip.github.io/smartej-technologies/v2/terms.html",
    }
    if sitemap_urls != expected_urls:
        errors.append("v2/sitemap.xml: URLs do not exactly match the three V2 pages")
except (OSError, ET.ParseError) as exc:
    errors.append(f"v2/sitemap.xml: invalid or unreadable XML ({exc})")

robots_path = ROOT / "robots.txt"
robots = robots_path.read_text(encoding="utf-8") if robots_path.is_file() else ""
if "https://parameshnag3-blip.github.io/smartej-technologies/v2/sitemap.xml" not in robots:
    errors.append("robots.txt: missing V2 sitemap directive")



products_path = ROOT / "v2/products.html"
products_source = products_path.read_text(encoding="utf-8") if products_path.is_file() else ""

# Check the Business Suite's separate in-browser dictionaries as well as the
# marketing-page dictionaries above. These keys are visible in its dashboard.
suite_i18n_path = ROOT / "v2/assets/business-suite-i18n.js"
suite_i18n_source = suite_i18n_path.read_text(encoding="utf-8") if suite_i18n_path.is_file() else ""
if "assets/business-suite-i18n.js" not in products_source:
    errors.append("v2/products.html: Business Suite translation script is not loaded")
selector_match = re.search(r'<select\b[^>]*id="language"[^>]*>(.*?)</select>', products_source, re.I | re.S)
if not selector_match:
    errors.append("v2/products.html: missing Business Suite language selector")
else:
    selected_locales = set(re.findall(r'<option\b[^>]*value="([^"]+)"', selector_match.group(1), re.I))
    expected_suite_locales = {"en", "hi", "or", "bn", "ta", "te", "mr", "gu"}
    if selected_locales != expected_suite_locales:
        errors.append("v2/products.html: Business Suite language selector locales do not match supported locales")
if "localStorage.getItem(preferenceKey)" not in suite_i18n_source or "localStorage.setItem(preferenceKey,selector.value)" not in suite_i18n_source:
    errors.append("Business Suite translations: language preference is not safely restored and saved")
suite_locales = ("or", "hi", "bn", "ta", "te", "mr", "gu")
suite_required_keys = (
    "Profit Planner",
    "Income minus expenses",
    "Manage everyday records in one place. Start by adding customers, stock and business transactions. Your records stay in this browser on this device.",
    "Estimated profit",
)
suite_keys_by_locale = {}
for locale in suite_locales:
    match = re.search(r"\n" + locale + r":\{([\s\S]*?)\n\}", suite_i18n_source)
    if not match:
        errors.append(f"Business Suite translations: missing {locale} dictionary")
        continue
    keys = set(re.findall(r"'((?:\\.|[^'])*)'\s*:", match.group(1)))
    suite_keys_by_locale[locale] = keys
    for key in suite_required_keys:
        if key not in keys:
            errors.append(f"Business Suite translations: {locale} missing key {key}")
if suite_keys_by_locale:
    all_suite_keys = set().union(*suite_keys_by_locale.values())
    for locale, keys in suite_keys_by_locale.items():
        missing = sorted(all_suite_keys - keys)
        if missing:
            errors.append(f"Business Suite translations: {locale} missing {len(missing)} shared key(s): {', '.join(missing)}")


# Keep the Business Suite backup restore boundary from silently weakening.
restore_guards = {
    "local-only storage disclosure": "Your records stay in this browser on this device.",
    "corrupt-storage fallback initializes movements": "catch(e){db={invoices:[],stock:[],transactions:[],customers:[],movements:[]}}",
    "storage failure warning": "Browser storage may be full or disabled. Export your records and try again.",
    "5 MiB backup size limit": "file.size>5*1024*1024",
    "supported backup format version": "parsed.version!==1",
    "restore collection count limits": "d[k].length<=10000",
    "movement history count limit": "d.movements.length>50000",
    "safe integer movement identifiers": "!Number.isSafeInteger(x.id)",
    "unique movement identifiers": "new Set((d.movements||[]).map(x=>String(x.id))).size",
    "invoice-to-income amount consistency": "?.amount!==x.total",
    "invoice-to-income date consistency": "?.date!==x.date",
    "confirmation before replacement": "if(!confirm('Restore this backup?",
    "rollback after failed persistence": "db=previous;renderAll()",
    "bounded invoice phone": "(x.phone??'').length<=50",
    "bounded stock SKU": "x.sku.length<=80",
    "bounded transaction notes": "x.note.length<=2000",
    "bounded customer email": "x.email.length<=254",
    "optional legacy-compatible safe stock movement reference": "x.stockId!==undefined&&(!num(x.stockId,1)||!Number.isSafeInteger(x.stockId))",
}
for label, fragment in restore_guards.items():
    if fragment not in products_source:
        errors.append(f"v2/products.html: missing backup restore safety guard: {label}")

if errors:
    print("\n".join("FAIL: " + item for item in errors))
    sys.exit(1)
print(f"PASS: checked {len(PAGES) + len(LEGAL_PAGES)} V2 pages, duplicate IDs, image alt text, safe external links, local references and {len(LOCALES)} locale keys")
