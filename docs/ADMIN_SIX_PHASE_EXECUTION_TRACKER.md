# Admin Dashboard & Enquiry Management — Six-Phase Execution Tracker

**Status date:** 2026-12-21  
**Scope:** Admin Dashboard Preview and Enquiry Management delivery track only. This is not the full SMARTEJ TECHNOLOGIES company roadmap.  
**Budget rule:** ₹0 work only unless the founder explicitly approves a cost.  
**Release rule:** Keep all work in the draft pull request. Do not merge, deploy, connect paid services, or use real customer data without explicit approval.

## Executive status

The six phases can be managed as one coordinated programme, with documentation, interface work, and free source-level checks progressed together. They cannot honestly be marked complete simultaneously: backend implementation depends on approved technical choices and may require infrastructure; runtime/security testing depends on an implemented system; production launch depends on passing those gates.

## Phase 1 — Requirements and scope freeze
**Status: Mostly complete; founder review still required.**

Deliverables:
- Admin modules and user journeys.
- Prototype boundaries and safe sample-data rules.
- Enquiry workflow, fields, actors, and acceptance criteria.
- Product and operations scope.

Exit gate:
- Founder confirms the initial module scope and priority order.
- No unresolved requirement that changes data sensitivity or access boundaries.

## Phase 2 — Data model, API and security design
**Status: Documentation prepared; not implemented.**

Deliverables:
- Conceptual admin database schema.
- Illustrative admin API contract.
- Backend security requirements and role/permission boundaries.
- Enquiry database design and security test specification.
- Backend implementation roadmap.

Exit gate:
- Technical architecture, hosting/database provider, data region, privacy obligations and cost ceiling are explicitly approved.
- Security design reviewed before any real data is accepted.

## Phase 3 — Admin interface and workflow prototype
**Status: Browser-only preview and module demos exist; runtime verification remains.**

Modules:
- Overview and dashboard search.
- Product catalogue.
- Enquiry management.
- Support management.
- Content workflow.
- Team/role roster.
- Audit-log preview.
- Aggregate reports/CSV export.

Remaining work:
- Run manual desktop and Android browser tests.
- Verify keyboard navigation, mobile layout, forms, storage failures, reload behavior and CSV export.
- Fix defects found and record evidence in the QA checklist.

Boundary:
- Browser localStorage is not a secure database. Demo role labels are not authorization. The audit preview is not an immutable audit service.

## Phase 4 — Backend, database and authentication
**Status: Not started; blocked on architecture and explicit approval.**

Required work after approval:
- Select and configure an affordable, suitable backend/database.
- Implement invitation-based admin authentication and secure sessions.
- Enforce authorization on the server for every action and record.
- Implement validated APIs, migrations, backups, rate limits and audit events.
- Replace browser-only demo storage with server-backed records.

No backend, database, live login, or production API is claimed to exist today. Do not create paid resources or spend money without approval.

## Phase 5 — Integrate admin modules
**Status: Not started; depends on Phase 4.**

Recommended implementation order:
1. Identity, roles and permissions.
2. Enquiry intake and management.
3. Product catalogue.
4. Support operations.
5. Content review and publishing workflow.
6. Team administration.
7. Audit trail.
8. Reports and controlled exports.

Exit gate:
- Each module uses the same trusted identity, authorization, validation and audit services.
- No module relies on client-side checks as its security boundary.

## Phase 6 — Testing, security and launch readiness
**Status: Plans/checklists exist; execution is pending.**

Required work:
- Automated unit, integration and end-to-end tests.
- Negative authorization tests, cross-user/team isolation tests and input validation tests.
- Backup/restore and failure-recovery checks.
- Accessibility and responsive-device review.
- Privacy, retention and incident-response review.
- Founder acceptance and a separate explicit launch approval.

Exit gate:
- All critical tests pass with recorded evidence.
- No unresolved critical/high security issue.
- Production data, privacy notices, support ownership, monitoring and rollback are ready.
- Launch is explicitly approved by the founder.

## Work that can proceed together now at ₹0

- Improve the existing static admin prototype.
- Complete and maintain requirements/design documents.
- Prepare synthetic test data and executable test cases.
- Run source-level checks and manual browser QA where available.
- Record defects, decisions and evidence in this tracker and QA checklist.

## Work that must remain gated

- Paid hosting, domains, database plans, email/SMS/OTP services or AI APIs.
- Creating or connecting production credentials and cloud resources.
- Collecting or importing real customer data.
- Deploying a live admin console or enabling real user access.
- Merging the draft PR or publishing changes.

## Current next action

Complete Phase 3 manual browser QA and fix any findings in the draft branch. In parallel, keep the Phase 4 architecture decision list ready, but do not activate infrastructure or incur costs.