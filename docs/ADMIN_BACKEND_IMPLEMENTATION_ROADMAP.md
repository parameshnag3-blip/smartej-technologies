# SMARTEJ TECHNOLOGIES — Admin Backend Implementation Roadmap

**Status:** Planning only; no backend has been implemented.  
**Budget:** Current phase remains ₹0. No paid service or recurring commitment is authorized.  
**Owner:** Founder approval required at every production gate.

## 1. Current baseline

The Admin Dashboard in `v2/admin-preview.html` is a static browser prototype. It uses fictional sample data and localStorage. It does not provide real authentication, server-side authorization, a database, secure audit history, live analytics or production exports.

Existing planning documents:
- `ADMIN_BACKEND_SECURITY_REQUIREMENTS.md`
- `ADMIN_DATABASE_SCHEMA.md`
- `ADMIN_API_CONTRACT.md`

These are design documents, not implemented systems.

## 2. Delivery principles

1. Preserve the working public website and prototype; build backend separately.
2. Start with one narrow workflow, not every module at once.
3. Use synthetic data until privacy, security and hosting decisions are approved.
4. Keep secrets out of GitHub and browser code.
5. Test denied access as carefully as allowed access.
6. Compare vendor cost, free-tier limits, exportability, security and lock-in before selecting services.
7. No paid service, domain, hosting, database, OTP, email or API subscription without explicit Founder approval.
8. Do not merge or deploy production functionality without explicit authorization.

## 3. Phase gates

### Phase 0 — Requirements freeze (₹0)
**Work**
- Confirm first production module and real workflow.
- Approve roles, permissions and record ownership.
- Inventory fields, purpose, sensitivity, retention and deletion.
- Define operational owner, support process and success criteria.
- Review schema and API contract.

**Exit gate**
- Founder approves the scope and policy documents.
- No unresolved question about who can read/change each record.

### Phase 1 — Technical decision and cost review (₹0 research)
**Work**
- Compare at least two suitable backend/database/identity approaches.
- Record free-tier quotas, billing triggers, data region, backup, export and account recovery.
- Identify whether a secure backend can be tested without introducing a payment method.
- Document migration and vendor-exit strategy.

**Exit gate**
- Written recommendation and total-cost forecast.
- Founder explicitly approves vendor choice and any recurring cost.
- If no safe ₹0 route exists, remain in documentation/prototype phase.

### Phase 2 — Backend foundation (only after approval)
**Work**
- Create separate development/test environments.
- Configure secret management and HTTPS.
- Integrate maintained identity provider; MFA for privileged accounts.
- Add server-side permission middleware and record-scope checks.
- Create first versioned database migrations.
- Add structured safe logging, request IDs and rate limits.

**Exit gate**
- No secrets in source/browser bundle.
- Authentication and authorization tests pass.
- Database is private and inaccessible directly from public browser clients.

### Phase 3 — First vertical slice: Enquiry Management
Recommended first module because it exercises the core admin pattern without needing the full content publishing or analytics system.

**Work**
- Secure list/detail/create/update endpoints.
- Assignment and status workflow.
- Field-level minimization for contact details.
- Server-generated audit events.
- Pagination, validation, concurrency and error handling.
- Admin UI connects only to the authenticated API.

**Exit gate**
- Each role's positive and negative access tests pass.
- Assigned-agent boundary is verified.
- Audit and retention behavior are reviewed.
- Synthetic-data end-to-end tests pass.

### Phase 4 — Add remaining modules incrementally
1. Product catalogue.
2. Support tickets and assignment.
3. Content drafts, revisions, review, approval and publishing.
4. Team and role administration.
5. Aggregate reports.
6. Controlled exports.

Each module gets its own requirements, permission tests, audit events, data-retention review and acceptance gate. Do not build all modules as one large release.

### Phase 5 — Production readiness
**Work**
- Independent security review and remediation.
- Backup restore test and documented recovery objectives.
- Monitoring, incident response, support ownership and privacy notices.
- Accessibility and device testing.
- Load and failure testing.
- Legal review of applicable Indian privacy, cybersecurity and business obligations.
- Final cost review.

**Exit gate**
- All production release gates in the security requirements are checked and evidence is recorded.
- Founder gives explicit written approval to release.

## 4. Module delivery sequence

| Order | Module | Why this order | Core acceptance evidence |
|---:|---|---|---|
| 0 | Identity + permissions foundation | Every protected module depends on it | MFA, server-side authorization, deny tests |
| 1 | Enquiries | Small, practical first workflow | Assignment boundaries, validation, audit |
| 2 | Product catalogue | Clear CRUD workflow, limited personal data | Role tests, history, archive behavior |
| 3 | Support | Builds on assignment and restricted details | Ticket scope, sensitive-field controls |
| 4 | Content workflow | Requires revision and approval controls | Separation of author/approver/publisher |
| 5 | Team & roles | High privilege; only after permission model is proven | Role-change approval and audit |
| 6 | Reports | Depends on trustworthy data | Aggregate-only scope and accuracy checks |
| 7 | Exports | Highest data-exfiltration risk | Purpose, permission, expiry and audit |

## 5. Definition of done for each module

A module is not complete merely because its screen looks finished. It must have:
- Approved user story and field inventory.
- Approved permission and record-scope matrix.
- Server-side validation and workflow rules.
- Database migration and rollback/recovery plan.
- Automated tests for authorized and unauthorized users.
- Audit events for sensitive actions.
- Privacy, retention and deletion behavior.
- Accessible responsive UI and tested error/empty/loading states.
- Documentation and acceptance evidence.
- Explicit approval before production release.

## 6. Work that can safely continue at ₹0

- Requirements, data dictionary and threat modelling.
- Role/permission matrices and synthetic test fixtures.
- UI refinement and source-level quality checks.
- Manual prototype testing with fictional data.
- Vendor/free-tier comparison without creating accounts or payment commitments.
- API and schema review.

Do not collect real enquiries, employee details, customer information or credentials in the prototype.

## 7. Current blockers

- First production module and business workflow need Founder confirmation.
- Role/permission matrix needs approval.
- Privacy purpose, field inventory, retention and deletion rules need approval.
- Backend/database/identity/hosting vendor not selected.
- No approved budget for recurring services.
- Browser runtime QA for the current prototype remains outstanding.

## 8. Immediate next task

Prepare the first-module requirements pack for Enquiry Management: user stories, field definitions, role access matrix, workflow states, validation rules and synthetic acceptance tests. Keep it vendor-neutral and free of real personal data.

**Release statement:** This roadmap is a plan, not an implementation promise. No backend, database, authentication or production system is created by this document.
