#!/usr/bin/env python3
"""Source-level safeguards for the Admin Login and Supabase integration."""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
page = ROOT / "v2" / "admin-console.html"
script = ROOT / "v2" / "admin-login.js"
config = ROOT / "v2" / "admin-config.js"
example = ROOT / "v2" / "admin-config.example.js"
migration_dir = ROOT / "supabase" / "migrations"
errors = []

for path in (page, script, config, example):
    if not path.is_file():
        errors.append(f"Missing required Admin Login file: {path.relative_to(ROOT)}")

if not errors:
    html = page.read_text(encoding="utf-8")
    js = script.read_text(encoding="utf-8")
    cfg = config.read_text(encoding="utf-8")
    example_cfg = example.read_text(encoding="utf-8")
    if '<form id="login-form" novalidate>' in html:
        errors.append("Admin login must not bypass native required/email/password validation")
    if 'id="email" name="email" type="email"' not in html or 'id="password" name="password" type="password"' not in html:
        errors.append("Admin login must use typed email and password inputs")
    if 'id="email"' not in html or 'type="email" autocomplete="username" required' not in html:
        errors.append("Admin email must be required and use native email validation")
    if 'type="password" autocomplete="current-password" required minlength="8"' not in html:
        errors.append("Admin password must be required and enforce the minimum length")
    compact_js = re.sub(r"\s+", "", js)
    if "form.reportValidity()" not in js or not re.search(r"finally\\{signInButton\\.disabled=false;?\\}", compact_js):
        errors.append("Admin sign-in must validate the form and always restore the submit button after network errors")
    if "resetPasswordForEmail(email," not in js or "redirectTo:location.origin+location.pathname" not in compact_js or not re.search(r"finally\\{resetButton\\.disabled=false;?\\}", compact_js):
        errors.append("Password reset must recover from network errors and always re-enable its button")
    if 'If the account is registered, a reset email will be sent.' not in js:
        errors.append("Password reset response must not reveal whether an email account exists")
    if 'name="robots" content="noindex,nofollow"' not in html:
        errors.append("Admin login page must be excluded from search indexing")
    if "Content-Security-Policy" not in html or "frame-ancestors 'none'" not in html:
        errors.append("Admin login page must declare a restrictive content security policy")
    for required in ("signInWithPassword", "resetPasswordForEmail", "auth.signOut", "org_memberships", "status"):
        if required not in js:
            errors.append(f"Admin login integration missing {required}")
    if "onAuthStateChange(async" in js:
        errors.append("Auth state callback must not await nested Supabase operations")
    if "signUp(" in js or "signUp (" in js:
        errors.append("Public self-registration must not be implemented")
    browser_sources = js + cfg + example_cfg
    if "service_role:" in browser_sources or "service_role=" in browser_sources or "serviceRole:" in browser_sources or "serviceRole=" in browser_sources:
        errors.append("A service-role secret value must never appear in browser configuration or code")
    public_config = re.search(r'supabaseUrl:"https://[a-z0-9]+\.supabase\.co",supabaseAnonKey:"sb_publishable_[A-Za-z0-9_-]+"', cfg)
    if not public_config:
        errors.append("Browser config must contain only a valid Supabase project URL and publishable key; never a secret key")
    if "Founder" not in html or "Manager" not in (ROOT / "supabase" / "README.md").read_text(encoding="utf-8") or "Staff" not in (ROOT / "supabase" / "README.md").read_text(encoding="utf-8"):
        errors.append("Founder/Manager/Staff role model must be documented")

migrations = sorted(migration_dir.glob("*.sql")) if migration_dir.exists() else []
if len(migrations) < 2:
    errors.append("Both ordered Admin backend migrations are required")
else:
    sql = "\n".join(p.read_text(encoding="utf-8") for p in migrations)
    for role in ("founder", "manager", "staff"):
        if role not in sql:
            errors.append(f"Database migrations are missing role {role}")
    if not re.search(r"enable row level security", sql, re.I):
        errors.append("Database migrations must enable Row Level Security")
    if not re.search(r"enable_signup\s*=\s*false", (ROOT / "supabase" / "config.toml").read_text(encoding="utf-8")):
        errors.append("Supabase public sign-up must remain disabled")

if errors:
    print("\n".join("FAIL: " + error for error in errors))
    sys.exit(1)
print("PASS: Admin login source safeguards, publishable-only browser config, no public signup/service-role key, RLS migration and three-role model")
