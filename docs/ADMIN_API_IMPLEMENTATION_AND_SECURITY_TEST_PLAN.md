# Admin API Implementation and Automated Security Test Plan

**Status:** Planning document only — no API or backend has been deployed  
**Related designs:** Admin schema, secure authentication, enquiry backend, product catalogue/admin dashboard  
**Environment rule:** Development and CI must use synthetic data only.

## 1. Objective

Define a safe, incremental implementation plan for the future SMARTEJ admin API. The API will be the trusted boundary between the admin interface and the database. Browser-side checks are usability features only; they are never authorization controls.

This document does not provision a cloud project, execute migrations, configure credentials, or create a live service.

## 2. Recommended logical architecture

1. **Admin web client:** responsive static frontend; contains no privileged credentials.
2. **Authentication provider:** invitation-only administrator identities, MFA for privileged roles, secure session lifecycle.
3. **Trusted API layer:** validates sessions, permissions, input schemas, rate limits, and business workflows.
4. **Database:** PostgreSQL candidate with row-level security as defense in depth.
5. **Audit service/table:** append-only security and business event trail, written by trusted server-side operations.
6. **Monitoring and backup:** operational alerts, encrypted backups, tested restoration and incident procedures.

The exact hosting and API runtime remain undecided until provider, region, pricing, and data-processing review are approved. Avoid exposing privileged database access directly to the browser.

## 3. API implementation conventions

### Request handling
- Require HTTPS in all non-local environments.
- Authenticate every admin request; reject missing, expired, revoked, or invalid sessions.
- Authorize the specific action and target record on the server for every request.
- Validate request body, query parameters, path identifiers, content type, and maximum payload size.
- Reject unknown fields on sensitive write endpoints to prevent mass assignment.
- Normalize values consistently and use parameterized database operations.
- Apply per-user and per-IP rate limits, with stricter limits for login and sensitive actions.
- Use request correlation IDs and safe structured logs.
- Use idempotency keys for retryable create/publish operations where duplicate effects are possible.
- Return generic client errors; never return SQL errors, stack traces, secrets, or internal policy details.

### Response shape
Successful responses should use a stable envelope such as:
- `data`: allow-listed result.
- `meta`: pagination or request metadata where applicable.
- `request_id`: correlation identifier.

Errors should use stable codes such as `UNAUTHENTICATED`, `FORBIDDEN`, `NOT_FOUND`, `VALIDATION_ERROR`, `RATE_LIMITED`, and `CONFLICT`. Do not reveal whether a protected record exists when that would enable enumeration.

### Pagination and filtering
- Enforce a default page size and a strict maximum.
- Use allow-listed sort fields and directions.
- Prefer cursor pagination for large or changing datasets.
- Bound search length and query complexity.
- Never accept arbitrary SQL fragments or raw filter expressions.

## 4. API rollout order

### Phase A — read-only foundation
- Health/readiness endpoint with no secret or infrastructure detail.
- Authenticated current-admin profile endpoint.
- Role/permission introspection limited to the current user's effective permissions.
- Read-only product catalogue and dashboard summary endpoints.
- Public catalogue endpoint returning published/public allow-listed fields only.

### Phase B — product workflow
- Create draft.
- Edit draft with version/ETag conflict detection.
- Submit for review.
- Approve/publish through a distinct permission and trusted server operation.
- Archive and restore with mandatory reason.
- Read immutable revision history.

### Phase C — enquiry workflow
- Public enquiry submission with strict field allow-list, spam controls, rate limits, and privacy notice.
- Staff-only enquiry search and detail.
- Assign/reassign, change status, and add internal notes through authorized operations.
- Prevent public callers from setting staff-only fields, status, owner, priority, or audit attribution.
- Keep customer personal data out of unrelated dashboard responses.

### Phase D — operational hardening
- Audit review interface.
- Alerting and security monitoring.
- Backup/restore exercise.
- Incident response and access revocation drill.
- Performance and accessibility verification.

Each phase requires its own review and acceptance before the next phase begins.

## 5. Authorization enforcement model

- Deny by default.
- Resolve the administrator identity from the verified session, never from a client-supplied user ID.
- Load effective permissions from trusted server/database state.
- Check permission, record scope, and workflow state on every operation.
- Use database row-level security as defense in depth; do not treat it as a replacement for API authorization.
- Protect role assignment and privilege escalation behind a separate, highly restricted operation.
- Re-check authorization inside the transaction for sensitive state transitions.
- Audit both successful and denied sensitive actions without logging secrets.
- Revoke active sessions when an administrator is disabled or has critical privileges changed.

## 6. Automated test strategy

### Unit tests
- Request schema validation and normalization.
- Permission evaluation and deny-by-default behavior.
- Product state transitions and publishing rules.
- Enquiry state transitions and staff-only field protection.
- Pagination bounds, sort allow-list, and error mapping.
- Audit event construction and sensitive-field redaction.

### Integration tests
Use an isolated disposable database and synthetic accounts/records:
- Migration applies cleanly from an empty database.
- Constraints, foreign keys, indexes, and RLS are active.
- Each API endpoint behaves correctly for authenticated and unauthenticated callers.
- Database transactions roll back fully after injected failures.
- Concurrent edits detect stale versions instead of silently overwriting data.
- Duplicate idempotency keys do not duplicate business actions.
- Public endpoints never expose draft/private products or private enquiry data.

### Negative authorization matrix
For every route, test:
1. No session.
2. Expired/revoked session.
3. Authenticated user with no relevant permission.
4. User with relevant permission but wrong record scope.
5. User attempting to alter protected fields.
6. User attempting cross-tenant or cross-owner access if tenant scoping is introduced.
7. User attempting privilege escalation or role self-assignment.

All cases must be denied safely and produce no unauthorized side effect.

### Security regression cases
- SQL injection strings in all text/search fields.
- Stored and reflected XSS payloads in product content and enquiry fields.
- CSRF against cookie-authenticated state changes.
- IDOR by substituting UUIDs and slugs.
- Mass assignment of role, owner, status, timestamps, and audit fields.
- Oversized request bodies, deeply nested JSON, malformed encodings, and invalid content types.
- Brute-force login and OTP abuse; rate-limit and lockout behavior.
- Session fixation, token replay, logout, revocation, and MFA enforcement.
- Open redirect and unsafe file upload attempts.
- Sensitive data and tokens appearing in logs, errors, URLs, or public responses.

## 7. CI pipeline proposal

For each pull request that changes API, schema, or security code:
1. Formatting and lint checks.
2. Static type checks where applicable.
3. Unit tests.
4. Start an isolated test database/service.
5. Apply migrations to a clean database.
6. Run schema and RLS checks.
7. Run integration and negative authorization tests.
8. Run dependency and secret scanning.
9. Run static analysis and applicable security scanners.
10. Publish test reports without exposing secrets or production data.

Required checks must be configured as branch protection before production-bound merges. A green static-site check alone is not evidence that backend security tests have run.

## 8. Test fixtures and data handling

- Use generated synthetic names, emails, product records, and enquiry records.
- Never copy production customer data into developer laptops, preview sites, issue comments, or CI logs.
- Store test credentials only in the CI secret store and rotate them.
- Use least-privilege test credentials; do not use production service-role keys.
- Reset disposable test data between suites.
- Ensure screenshots, logs, and artifacts do not contain personal or secret information.

## 9. Observability and operational readiness

- Record request ID, route template, duration, status, actor identifier where appropriate, and safe event category.
- Do not log passwords, OTPs, access tokens, session cookies, database URLs, or full enquiry content.
- Alert on repeated authorization failures, login abuse, unusual publishing activity, and elevated error rates.
- Define service owner, escalation path, retention period, and incident severity levels before launch.
- Test access revocation and restore procedures.
- Document rollback steps for application releases and database migrations.

## 10. Release gates

No real users or customer records until all are satisfied:
- Provider, region, data processing, and cost ceiling approved explicitly.
- Independent review of authentication, authorization, RLS, and schema.
- Required CI checks and negative security tests pass.
- No unresolved critical/high security findings.
- Backup restore and rollback demonstrated in a non-production environment.
- Privacy notice, retention, deletion, incident response, and support ownership documented.
- Monitoring and least-privilege operational access configured.
- Explicit founder approval for production activation.

## 11. Immediate next action

Review the existing draft specifications together. Resolve permission inconsistencies and confirm the API runtime/provider and monthly cost ceiling before writing executable migrations or connecting the admin interface. Until then, continue with documentation and synthetic test design only.
