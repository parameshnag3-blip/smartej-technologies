# SMARTEJ TECHNOLOGIES — Admin Dashboard Module QA

**Review date:** 2026-12-24  
**File reviewed:** `v2/admin-preview.html`  
**Status:** Static source review; manual browser QA not yet performed.  
**Data policy:** Fictional sample data only. Do not enter real customer, employee, password, or business-confidential data.

## Confirmed preview navigation/modules

The current admin preview contains navigation anchors for:

1. Overview
2. Products
3. Catalogue / product management
4. Billing
5. Enquiries
6. Enquiry desk
7. Customers
8. Operations
9. Support desk
10. Content
11. Team & roles
12. Audit log
13. Reports
14. Quick links

The page explicitly states that it is not connected to live systems, has no admin login, no database, no customer record access, and uses illustrative figures. Browser-only forms and sample records must not be treated as operational admin functions.

## Module acceptance checklist

### Global / shell
- [ ] Open page on Android Chrome and desktop browser.
- [ ] Confirm prototype warning is visible without scrolling.
- [ ] Confirm navigation anchors work and focus state is visible.
- [ ] Confirm search matches expected sections and clear-search resets state.
- [ ] Confirm no hidden form submits data to a remote server.
- [ ] Confirm all sample labels and metrics remain clearly marked as fictional.

### Overview
- [ ] Sample metric cards render without clipping.
- [ ] Business activity chart has accessible text alternative.
- [ ] Recent activity is clearly identified as demo timeline.

### Products and Catalogue
- [ ] Add/edit/delete controls validate required fields.
- [ ] Duplicate SKU/product behavior is clear.
- [ ] Quantity/price values reject negative, malformed and extreme inputs.
- [ ] Empty states and long names render correctly.
- [ ] Browser refresh behavior and localStorage scope are documented.

### Billing
- [ ] Invoice creation validates required fields and numeric ranges.
- [ ] Totals, tax display, rounding and print output are checked independently.
- [ ] Invoice numbering collision and duplicate-submit behavior are tested.
- [ ] No claim of statutory GST compliance is made.

### Enquiries and Enquiry desk
- [ ] Status transitions reject invalid paths.
- [ ] Search/filter and assignment behavior are tested with synthetic records.
- [ ] Long enquiry text and special characters render safely.
- [ ] No contact details or real enquiries are entered in preview.

### Customers
- [ ] Create/edit/delete and duplicate handling are tested using fictional records.
- [ ] Search, empty state and export behavior are reviewed.
- [ ] Sensitive fields are not displayed unnecessarily.

### Operations
- [ ] Each operation has a defined owner and permission requirement.
- [ ] Destructive actions require confirmation in a future production design.
- [ ] Failure and retry states are clear.

### Support desk
- [ ] Ticket creation validates summary, category and priority.
- [ ] Status and assignment changes are tested.
- [ ] User feedback is announced accessibly.
- [ ] Only fictional support tickets are used.

### Content
- [ ] Draft/review/approve/publish states are distinct.
- [ ] Role permissions and revision history are specified before backend work.
- [ ] Untrusted rich text is sanitized in any future implementation.

### Team & roles
- [ ] Role labels match the approved role matrix.
- [ ] No self-service privilege escalation is possible in a future backend.
- [ ] Role changes require re-authentication/strong authorization and audit events.

### Audit log
- [ ] Events include actor, action, target, outcome and timestamp.
- [ ] Secrets, passwords, OTPs, tokens and unnecessary personal data are never logged.
- [ ] Ordinary users cannot modify or delete audit records in a future backend.

### Reports and Quick links
- [ ] Sample values are not represented as actual revenue or live analytics.
- [ ] Exports are permission-gated, bounded, and audited in any production design.
- [ ] Links resolve to the intended preview sections/pages.

## Release blockers

- No secure authentication or server-side authorization.
- No production backend or live database.
- Browser/localStorage state is not a secure source of truth.
- No verified production audit log, export controls, backup, monitoring, or access lifecycle.
- No manual Android/browser test evidence attached.

**Decision:** UI prototype only. Do not connect real data or present this dashboard as a live admin console.
