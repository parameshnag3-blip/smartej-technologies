# Release Manual QA Record Template

**Purpose:** Capture real desktop/mobile and Business Suite manual-test evidence before release. This is a blank recording template, not a statement that tests have passed.

## Test session details
- Tester:
- Date/time (with timezone):
- Device:
- OS version:
- Browser and version:
- Network condition:
- Test profile: disposable browser profile / fictional data only
- Candidate branch and commit SHA:

## Eight-language homepage smoke test

For every row, record the exact URL tested, device/browser, viewport, result, issue ID, and evidence location. Repeat on desktop and Android/mobile.

| Locale | URL | Desktop result | Android/mobile result | Issue / evidence |
|---|---|---|---|---|
| English | `/` | Not run | Not run | |
| Odia | `/or/` | Not run | Not run | |
| Hindi | `/hi/` | Not run | Not run | |
| Bengali | `/bn/` | Not run | Not run | |
| Tamil | `/ta/` | Not run | Not run | |
| Telugu | `/te/` | Not run | Not run | |
| Marathi | `/mr/` | Not run | Not run | |
| Gujarati | `/gu/` | Not run | Not run | |

### Per-locale checks
- [ ] Direct page load and refresh succeed.
- [ ] Correct language appears in page title, hero/banner, navigation, service and product copy.
- [ ] No other locale's hero/banner text appears accidentally.
- [ ] Language selector lists all eight languages and navigates to the expected locale.
- [ ] Navigation targets work: Home, About, Services, Products, Contact.
- [ ] Mobile menu opens/closes, keyboard Escape closes it where supported, and no horizontal overflow occurs.
- [ ] Keyboard focus, skip link, form labels, image alt text and reduced-motion behavior are usable.
- [ ] Contact form validates inputs and visibly explains that submissions are not sent to a server-side inbox.
- [ ] Product labels distinguish prototypes/research from live production services.
- [ ] No uncaught console errors; local assets load.

## Business Suite backup/restore tests

Use fictional records in a disposable browser profile. Never use real customer, tax, or financial records.

| Case | Expected result | Result (Not run / Pass / Fail) | Notes / evidence |
|---|---|---|---|
| Export a valid backup | JSON downloads and contains expected demo collections | Not run | |
| Restore a valid backup | Confirmation appears; demo records restore | Not run | |
| Cancel restore | Existing demo records remain unchanged | Not run | |
| Oversized backup | Rejected without changing existing records | Not run | |
| Unsupported version / malformed JSON | Rejected safely | Not run | |
| Excessive collection or movement count | Rejected safely | Not run | |
| Duplicate or invalid identifiers | Rejected safely | Not run | |
| Invalid dates / inconsistent invoice totals | Rejected safely | Not run | |
| Invalid movement reference / quantity | Rejected safely | Not run | |
| Legacy movement without optional stockId | Compatible backup remains restorable | Not run | |
| Storage quota failure during restore | Previous in-memory state is restored | Not run | |
| File input after failed restore | Input can be selected again | Not run | |

## Accessibility and release observations
- Accessibility issues:
- Browser console errors:
- Broken links/assets:
- Data-loss or recovery observations:
- Security/privacy concerns:
- Blocking issue IDs:
- Retest date and result:

## Sign-off
- [ ] All eight locales tested on desktop.
- [ ] All eight locales tested on Android/mobile.
- [ ] Backup/restore matrix executed with fictional data.
- [ ] Blocking defects fixed and retested.
- [ ] Independent security review completed and recorded.
- [ ] Live Pages source and deployed result checked after separately approved deployment.

**Release decision:** HOLD until applicable checks have actual evidence and all required approvals are obtained.

**Boundary:** This template does not authorize merge, deployment, SQL migration execution, paid services, production database provisioning, or use of real customer data.