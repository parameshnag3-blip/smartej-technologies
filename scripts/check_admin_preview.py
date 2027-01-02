#!/usr/bin/env python3
"""Regression checks for the public, static Admin Dashboard preview."""
from html.parser import HTMLParser
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
PAGE = ROOT / "v2" / "admin-preview.html"
ARCH = ROOT / "ADMIN_SYSTEM_ARCHITECTURE.md"
errors = []

class AdminAudit(HTMLParser):
    def __init__(self):
        super().__init__()
        self.ids = []
        self.fragments = []
        self.password_fields = []
        self.remote_forms = []
        self.main_landmark = 0
        self.nav_landmark = 0
        self.live_region = 0

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if attrs.get("id"):
            self.ids.append(attrs["id"])
        if tag == "a" and attrs.get("href", "").startswith("#"):
            self.fragments.append(attrs["href"][1:])
        if tag == "main":
            self.main_landmark += 1
        if tag == "nav":
            self.nav_landmark += 1
        if attrs.get("aria-live"):
            self.live_region += 1
        if tag == "input" and attrs.get("type", "text").lower() in {"password", "email", "tel"}:
            self.password_fields.append(attrs.get("id") or attrs.get("type"))
        if tag == "form" and attrs.get("action", "").startswith(("http://", "https://", "//")):
            self.remote_forms.append(attrs.get("id") or attrs["action"])

if not PAGE.is_file():
    errors.append("Admin preview page is missing")
else:
    html = PAGE.read_text(encoding="utf-8")
    audit = AdminAudit()
    audit.feed(html)
    duplicates = sorted({item for item in audit.ids if audit.ids.count(item) > 1})
    if duplicates:
        errors.append("Duplicate HTML IDs: " + ", ".join(duplicates))
    missing = sorted(set(audit.fragments) - set(audit.ids))
    if missing:
        errors.append("Navigation points to missing section IDs: " + ", ".join(missing))
    if audit.main_landmark != 1:
        errors.append(f"Expected exactly one main landmark, found {audit.main_landmark}")
    if audit.nav_landmark < 1:
        errors.append("Dashboard navigation landmark is missing")
    if audit.live_region < 3:
        errors.append("Expected accessible live feedback regions for demo workflows")
    if audit.password_fields:
        errors.append("Preview must not collect credentials or personal contact fields: " + ", ".join(audit.password_fields))
    if audit.remote_forms:
        errors.append("Preview forms must not submit to external services: " + ", ".join(audit.remote_forms))
    required_copy = (
        "Prototype notice — not connected to live systems",
        "There is no admin login, database, customer record access, or live analytics",
        "Do not enter passwords, personal information, or real customer data here",
        "This does not publish to the live website",
    )
    for phrase in required_copy:
        if phrase not in html:
            errors.append("Missing safety/preview disclosure: " + phrase)
    if not re.search(r"localStorage", html):
        errors.append("Expected browser-local demo storage disclosure/implementation")
    for risky in ("fetch(", "XMLHttpRequest", "WebSocket("):
        if risky in html:
            errors.append("Static preview unexpectedly contains network integration: " + risky)

if not ARCH.is_file():
    errors.append("Admin architecture document is missing")
else:
    doc = ARCH.read_text(encoding="utf-8")
    for role in ("Founder", "Manager", "Staff"):
        if not re.search(r"\b" + role + r"\b", doc):
            errors.append("Architecture role matrix is missing requested role: " + role)
    if "least privilege" not in doc.lower():
        errors.append("Architecture must retain least-privilege authorization")
    if "server/database" not in doc:
        errors.append("Architecture must require server/database-side authorization")

if errors:
    print("\n".join("FAIL: " + error for error in errors))
    sys.exit(1)
print("PASS: Admin preview navigation, accessibility hooks, privacy boundaries, static-only safeguards and Founder/Manager/Staff architecture")
