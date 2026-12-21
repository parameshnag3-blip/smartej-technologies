# Admin Dashboard & Enquiry Management — Six-Phase Execution Tracker

**Status date:** 2026-12-21  
**Scope:** Admin Dashboard and Enquiry Management delivery track only; not the full company roadmap.  
**Budget rule:** ₹0 unless the Founder explicitly approves a cost.  
**Release rule:** Keep the dashboard work in its draft pull request. Do not merge, deploy, provision services, or use real customer data without explicit approval.

## Executive status

The programme has six sequential phases. Documentation and static prototype work can progress at ₹0. Backend provisioning, real data, security testing and production release remain gated. Do not describe a browser-only preview as a live admin system.

## Phase 1 — Requirements and planning

**Status: Planning package prepared; Founder policy approval pending.**

Deliverables:
- Admin module scope and priority order.
- User roles, intended access boundaries and user journeys.
- Enquiry fields, data minimization, workflow states and transitions.
- Functional acceptance criteria and non-functional requirements.
- Supporting database design, API contract and security test specifications.

Primary record: `docs/ADMIN_PHASE1_REQUIREMENTS_FREEZE.md`.

**Exit gate:** Founder confirms first production scope, role/access matrix, data fields, retention/privacy approach and operational owner. No vendor or cost approval is implied.

## Phase 2 — Technology and cost research

**Status: Next; research only.**

Compare at least two suitable backend/database/identity approaches. Record:
- Free-tier quotas, usage limits and billing triggers.
- Whether a payment method is required and what could cause charges.
- India data-region availability and data-transfer implications.
- Authentication/MFA, server-side authorization and row-level controls.
- Backup/restore, audit, exportability, account recovery and vendor exit.
- Operational complexity and realistic ₹0 limitations.

**Exit gate:** A written vendor-neutral comparison and recommendation. No account creation, credentials, payment method, provisioning or paid commitment without explicit Founder approval.

## Phase 3 — Secure backend foundation

**Status: Not started; blocked on Phase 2 review and explicit approval.**

Only after approval:
- Create separate development/test environments.
- Configure managed authentication and privileged-account MFA.
- Implement server-side authorization and record-scope checks.
- Add versioned migrations, private database access, secrets management, rate limits and safe logging.
- Verify negative authorization tests before any real data.

## Phase 4 — Enquiry Management

**Status: Requirements and prototype prepared; production implementation not started.**

After the secure foundation:
- Implement intake, list/detail, assignment, status transitions and internal notes.
- Add server validation, bounded pagination, concurrency controls and server-side audit.
- Connect the UI only to authenticated APIs.
- Test every role's allowed and denied access using synthetic records.

## Phase 5 — Other Admin Modules

**Status: Static previews only; production integration not started.**

Implement incrementally after the enquiry vertical slice:
1. Product catalogue.
2. Support tickets and assignment.
3. Content drafts, review and publishing.
4. Team and role administration.
5. Audit views.
6. Aggregate reports and controlled exports.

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

## Current next action

Begin Phase 2 as research-only work. Keep all options unprovisioned and report any free-tier billing risks before seeking approval.
