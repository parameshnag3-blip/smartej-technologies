# Admin Dashboard & Enquiry Management — Six-Phase Execution Tracker

**Status date:** 2026-12-21  
**Scope:** Admin Dashboard and Enquiry Management delivery track only; not the full company roadmap.  
**Budget rule:** ₹0 unless the Founder explicitly approves a cost.  
**Release rule:** Keep the dashboard work in its draft pull request. Do not merge, deploy, provision services, or use real customer data without explicit approval.

## Executive status

The programme has six sequential phases. Documentation and static prototype work can progress at ₹0. Backend provisioning, real data, security testing and production release remain gated. Do not describe a browser-only preview as a live admin system.

## Phase 1 — Requirements and planning

**Status: Planning package prepared; Founder policy approval pending.**

Deliverables prepared:
- Admin module scope and priority order.
- User roles, intended access boundaries and user journeys.
- Enquiry fields, data minimization, workflow states and transitions.
- Functional acceptance criteria and non-functional requirements.
- Supporting database design, API contract and security test specifications.

Primary record: `docs/ADMIN_PHASE1_REQUIREMENTS_FREEZE.md`.

Founder still needs to confirm policy-sensitive choices: first production scope, final role/access matrix, exact contact fields, retention/privacy approach and operational owner.

## Phase 2 — Technology and cost research

**Status: Desk research completed; Founder approved a ₹0-only direction. Supabase Free is selected as the provisional proof-of-concept candidate; final provisioning approval remains pending.**

Compared Supabase and Firebase using official provider documentation:
- Data model and fit for relational admin workflows.
- Free-tier quotas, inactivity/quota behavior and billing triggers.
- Mumbai/Delhi region availability.
- Authentication and authorization options.
- Backup/restore limitations and vendor-exit considerations.

Primary record: `docs/PHASE2_TECHNOLOGY_COST_RESEARCH.md` and `docs/SECURE_BACKEND_PROVIDER_EVALUATION.md`.

**Research result and Founder direction (2026-12-21):** Founder approved continuing with free technology and no spending. Supabase Free is the provisional candidate because its relational database fits the admin workflow. This is approval of the ₹0-only direction, not permission to add a payment method, upgrade, or use paid services. No Supabase account, project, credentials or database has been created.

**Exit gate:** Before any external cloud account/project is created, obtain explicit confirmation for that setup. First prepare a no-cost proof-of-concept plan and verify whether the Free tier's pause and backup limitations are acceptable. If security or recovery requirements cannot be met at ₹0, remain in prototype mode.

## Phase 3 — Secure backend foundation

**Status: Not started; blocked on explicit external project/provisioning approval.**

Only after approval:
- Create development/test environments.
- Configure managed authentication and privileged-account MFA.
- Implement server-side authorization and record-scope checks.
- Add versioned migrations, private database access, secrets management, rate limits and safe logging.
- Verify negative authorization tests before any real data.

## Phase 4 — Enquiry Management

**Status: Requirements and browser-only prototype prepared; production implementation not started.**

After the secure foundation:
- Implement intake, list/detail, assignment, status transitions and internal notes.
- Add server validation, bounded pagination, concurrency controls and server-side audit.
- Connect the UI only to authenticated APIs.
- Test every role's allowed and denied access using synthetic records.

## Phase 5 — Other Admin Modules

**Status: Consolidated browser-only previews prepared; production integration not started.**

Implement incrementally after the enquiry vertical slice:
1. Product catalogue.
2. Product Billing & Invoices browser-only preview: fictional invoice register, payment-stage demo, local summary totals and CSV export; not connected to Business Suite, payments or a backend.
3. Support tickets and assignment.
4. Content drafts, review and publishing.
5. Team and role administration.
6. Audit views.
7. Aggregate reports and controlled exports.

Every module must use the same trusted identity, authorization, validation, audit and privacy controls.

## Phase 6 — Production security testing and launch readiness

**Status: Test plans prepared; execution pending a working backend.**

Required evidence:
- Automated unit, integration and end-to-end tests.
- Negative authorization and cross-team isolation tests.
- Input validation, rate-limit and concurrency tests.
- Backup/restore and failure-recovery evidence.
- Accessibility and real-device checks.
- Privacy, retention, incident response and independent security review.
- Explicit Founder acceptance and separate production launch approval.

## Current implementation boundary

The current admin preview is a browser-only demonstration using fictional sample data and localStorage. It has no real login, backend, database, server-side authorization, immutable audit service or live analytics. The role labels are illustrative. Do not enter real customer or confidential data.

## Work permitted now at ₹0

- Requirements and design documentation.
- Vendor-neutral research without creating accounts.
- Static UI refinement and source-level checks.
- Synthetic data and test-case preparation.

## Explicitly gated work

- Paid hosting, domain, database, email/SMS/OTP or AI services.
- External account creation, credentials or cloud provisioning.
- Real customer/employee data collection or import.
- Production admin access, merge or deployment.

## Design work completed (2026-12-21)

- `docs/SUPABASE_FREE_POC_SETUP_CHECKLIST.md` — no-cost setup preparation and acceptance gates; no project created.
- `supabase/poc_schema_design.sql` and `docs/SUPABASE_POC_SCHEMA_REVIEW.md` — draft six-table schema/RLS design and identified gaps; SQL not executed or security-tested.
- `docs/SECURE_ENQUIRY_WORKFLOW_API_RPC_DESIGN.md` — proposed role-checked operations, status transitions, transaction atomicity, optimistic concurrency, idempotency, audit requirements and error contract.
- `docs/ENQUIRY_WORKFLOW_SECURITY_TEST_CASES.md` — positive/negative role, cross-team, atomicity, concurrency, abuse, redaction and recovery test cases.
- `docs/ADMIN_BACKEND_STATIC_SECURITY_GAP_REVIEW.md` — source-only review found that Auditor currently has raw enquiry and note access via shared RLS helper; audit-event scope, SECURITY DEFINER grants, disabled-user policies and status-model consistency also need remediation.

**Important remaining gaps:** Auditor data redaction is not implemented; trusted write APIs/RPCs are not implemented; public intake and rate limiting are not implemented; audit storage is not tamper-proof; MFA, backup/restore and all runtime security tests remain pending. These documents are design artifacts, not evidence of a working or secure backend.

## Work completed in this session (2026-12-21)

- Added a Product Billing & Invoices panel to `v2/admin-preview.html`: fictional invoice records, stage changes, summary totals, CSV export and reset-to-sample action. It uses a separate browser-local demo store and is not connected to Business Suite invoices, payment processing or a backend.
- Updated PR #62 to describe the billing preview and preserve Draft status.
- Revised `supabase/poc_schema_design.sql`: Auditor removed from raw enquiry/note access; direct audit-event access limited to active Founder; Auditor/Analyst remain denied direct table access; active profile checks added to profile/membership reads; helper EXECUTE grants explicitly restricted to authenticated users; enquiry team_id made mandatory; updated_at trigger added; `closed`/`reopened` removed from stored status enum.
- Aligned schema review, workflow API design and security test specification with the revised draft.
- Static checks on the admin preview: all 9 inline JavaScript blocks compile; no duplicate element IDs; all in-page navigation anchors resolve. No GitHub Actions run or combined status was returned for the inspected commit, and no SQL runtime tests were run.


## Additional preview work (2026-12-21)

- Added a Customer Management browser-only module to `v2/admin-preview.html`: fictional aliases, service category, relationship stage, stage updates, remove action and CSV export.
- Added a privacy notice explicitly prohibiting real customer names, contact details, addresses, identity details and payment information.
- Customer demo data is stored only in this browser's localStorage under a separate demo key; no CRM, backend, login, shared database or real customer records are connected.
- Re-ran source-level checks after the update: all 10 inline JavaScript blocks compile with the JavaScript parser; no duplicate HTML IDs; every in-page navigation anchor resolves. These are static checks only, not browser interaction, accessibility, responsive-device or production tests.
- Latest customer-preview source commit: `e7b8a861bc9e52f11d5f62bfbc6dd98241dcfa10`.

**Next safe task:** continue the remaining preview-only module review and responsive/accessibility improvements, then prepare a concise manual test checklist. Backend provisioning, real data, merge and deployment remain gated.

## Current next action

Continue preview-only quality improvements and prepare manual browser/device test steps. Once the Founder tests the preview and reports issues, fix them on the draft branch. Keep backend provisioning, SQL execution, real customer data, merge and deployment separately gated by explicit approval.
