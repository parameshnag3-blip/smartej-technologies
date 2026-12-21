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

**Status: Desk research completed; provider decision pending.**

Compared Supabase and Firebase using official provider documentation:
- Data model and fit for relational admin workflows.
- Free-tier quotas, inactivity/quota behavior and billing triggers.
- Mumbai/Delhi region availability.
- Authentication and authorization options.
- Backup/restore limitations and vendor-exit considerations.

Primary record: `docs/PHASE2_TECHNOLOGY_COST_RESEARCH.md` and `docs/SECURE_BACKEND_PROVIDER_EVALUATION.md`.

**Research result:** Supabase is the provisional front-runner for the relational admin data model; Firebase remains a credible alternative. Neither provider is approved or provisioned. No account, credentials, payment method or paid service has been created.

**Exit gate:** Founder reviews the comparison and explicitly approves whether to run a development-only proof-of-concept. If the ₹0 path cannot meet the security and backup requirements, remain in prototype mode.

## Phase 3 — Secure backend foundation

**Status: Not started; blocked on Phase 2 decision and explicit approval.**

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

Phase 2 desk research is complete. Wait for Founder approval before provisioning a development proof-of-concept. Continue only with free documentation or static UI work in the draft branch.
