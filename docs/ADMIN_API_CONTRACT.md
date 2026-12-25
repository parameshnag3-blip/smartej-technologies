# SMARTEJ TECHNOLOGIES — Proposed Admin API Contract

**Status:** Illustrative contract only — not implemented  
**Scope:** Future secure admin backend  
**Budget:** ₹0 planning phase; no paid API, hosting, database or identity service is approved.

## 1. Current-state warning

The current admin dashboard is a static browser preview. It has no API server, database, authentication, server-side permissions or live business data. The routes and examples below describe a future contract only; they are not working endpoints.

All protected operations must be enforced by a trusted backend. Hiding a button or checking a role in JavaScript is not authorization.

## 2. API conventions

- Base path proposal: `/api/v1`.
- Transport: HTTPS only in production; JSON request and response bodies.
- Authentication: session established by the selected identity provider; privileged users require MFA.
- Browser session cookies, if used, must be Secure, HttpOnly and SameSite with CSRF protection for state-changing requests.
- Content type: `application/json`; reject unsupported media types.
- Timestamps: ISO 8601 UTC.
- IDs: opaque UUID/ULID strings.
- All list endpoints use bounded pagination and stable sorting.
- All write endpoints validate input server-side and apply permission and record-scope checks.
- Return only fields required for the user's task.
- Never return secrets, password hashes, OTPs, session tokens or internal credentials.
- Apply request size limits, rate limits and security headers.
- Version breaking changes; do not silently change response meanings.

## 3. Standard response shapes

### Successful single-resource response
```json
{
  "data": {
    "id": "opaque-id",
    "status": "in_progress",
    "createdAt": "2026-12-21T10:00:00Z",
    "updatedAt": "2026-12-21T10:15:00Z"
  },
  "meta": {
    "requestId": "correlation-id"
  }
}
```

### Successful list response
```json
{
  "data": [],
  "page": {
    "limit": 25,
    "nextCursor": null
  },
  "meta": {
    "requestId": "correlation-id"
  }
}
```

Use cursor pagination for changing datasets. Enforce a default limit (for example, 25) and a hard maximum (for example, 100). A client must not be able to request unbounded records.

### Error response
```json
{
  "error": {
    "code": "VALIDATION_FAILED",
    "message": "One or more fields are invalid.",
    "fieldErrors": {
      "status": "Unsupported value."
    }
  },
  "meta": {
    "requestId": "correlation-id"
  }
}
```

Error messages must not reveal whether a private account, record or contact exists. Do not include stack traces, SQL, secrets or internal service details.

## 4. HTTP status and error conventions

| Status | Meaning | Example code |
|---|---|---|
| 200 | Successful read/update | `OK` |
| 201 | Resource created | `CREATED` |
| 202 | Async job accepted | `ACCEPTED` |
| 204 | Successful delete/archive with no body | — |
| 400 | Malformed request | `BAD_REQUEST` |
| 401 | Missing/invalid authentication | `UNAUTHENTICATED` |
| 403 | Authenticated but not permitted | `FORBIDDEN` |
| 404 | Resource absent or intentionally concealed | `NOT_FOUND` |
| 409 | Conflict, duplicate or stale version | `CONFLICT` |
| 413 | Request too large | `PAYLOAD_TOO_LARGE` |
| 422 | Valid JSON but invalid fields/workflow | `VALIDATION_FAILED` |
| 429 | Rate limit exceeded | `RATE_LIMITED` |
| 500 | Unexpected server error | `INTERNAL_ERROR` |
| 503 | Temporarily unavailable | `SERVICE_UNAVAILABLE` |

## 5. Authentication and session route family

Actual sign-in, MFA, recovery and token/session lifecycle should be delegated to the selected maintained identity provider rather than implemented as a home-grown password/OTP system.

| Method | Illustrative route | Required access | Purpose |
|---|---|---|---|
| GET | `/auth/session` | Authenticated | Return current safe session/user summary |
| POST | `/auth/logout` | Authenticated | Revoke current session |
| POST | `/auth/revoke-sessions` | User re-authentication or privileged support flow | Revoke other sessions |
| POST | `/auth/recovery/start` | Public, heavily rate-limited | Start provider-managed recovery |
| POST | `/auth/recovery/complete` | Provider-verified recovery | Complete recovery |

Do not expose password or OTP values through this API contract. Login, recovery and MFA must use provider-approved flows with abuse protection and safe generic errors.

## 6. Proposed permission matrix

The following is a starting proposal, not approved policy. Server-side permission keys and record scope must be finalized before coding.

| Action | Founder Admin | Operations Admin | Product Manager | Content Manager | Support Agent | Read-only Analyst |
|---|---:|---:|---:|---:|---:|---:|
| View dashboard aggregates | Yes | Yes | Limited | Limited | Limited | Yes |
| Manage users/roles | Yes | No | No | No | No | No |
| Manage product catalogue | Yes | Limited | Yes | No | No | No |
| View/update enquiries | Yes | Assigned/team scope | No | No | No | Aggregate only |
| View/update support tickets | Yes | Team scope | No | No | Assigned only | Aggregate only |
| Draft/edit content | Yes | No | No | Yes | No | No |
| Approve/publish content | Explicit grant | No | No | No by default | No | No |
| View detailed audit events | Yes | Limited security events | No | No | No | No |
| Request aggregate export | Yes | Approved scope | Product scope | Content scope | No by default | Aggregate only |
| Request record-level export | Explicit grant + reason | No by default | No | No | No | No |

All access is deny-by-default. Founder Admin should be a narrowly assigned role, protected by MFA and audited. Sensitive actions may require step-up authentication or a second approver.

## 7. Module route families

### Users and role assignments
| Method | Route | Permission |
|---|---|---|
| GET | `/admin/users` | `users.read` |
| GET | `/admin/users/{userId}` | `users.read` and scope |
| PATCH | `/admin/users/{userId}/status` | `users.manage_status` |
| GET | `/admin/roles` | `roles.read` |
| PUT | `/admin/users/{userId}/roles` | `users.assign_roles` |

Role assignment must validate allowed role codes, scope, expiry and actor authority. Do not accept arbitrary permission lists from the browser.

### Product catalogue
| Method | Route | Permission |
|---|---|---|
| GET | `/admin/products` | `products.read` |
| POST | `/admin/products` | `products.create` |
| GET | `/admin/products/{productId}` | `products.read` |
| PATCH | `/admin/products/{productId}` | `products.update` |
| POST | `/admin/products/{productId}/archive` | `products.archive` |

Example create body:
```json
{
  "name": "Example product",
  "slug": "example-product",
  "summary": "Fictional sample summary"
}
```

### Enquiries
| Method | Route | Permission |
|---|---|---|
| GET | `/admin/enquiries` | `enquiries.read_assigned` or broader approved scope |
| POST | `/admin/enquiries` | `enquiries.create` |
| GET | `/admin/enquiries/{enquiryId}` | `enquiries.read_assigned` and record scope |
| PATCH | `/admin/enquiries/{enquiryId}` | `enquiries.update_assigned` and record scope |
| POST | `/admin/enquiries/{enquiryId}/assign` | `enquiries.assign` |

Example status update:
```json
{
  "status": "in_progress",
  "expectedVersion": 3
}
```

### Support
| Method | Route | Permission |
|---|---|---|
| GET | `/admin/support/tickets` | `support.read_assigned` or approved broader scope |
| POST | `/admin/support/tickets` | `support.create` |
| GET | `/admin/support/tickets/{ticketId}` | `support.read_assigned` and record scope |
| PATCH | `/admin/support/tickets/{ticketId}` | `support.update_assigned` and record scope |
| POST | `/admin/support/tickets/{ticketId}/assign` | `support.assign` |

Ticket bodies and attachments require separate field-level authorization and retention rules.

### Content workflow
| Method | Route | Permission |
|---|---|---|
| GET | `/admin/content` | `content.read` |
| POST | `/admin/content` | `content.create` |
| PATCH | `/admin/content/{contentId}` | `content.edit` |
| POST | `/admin/content/{contentId}/submit-review` | `content.submit_review` |
| POST | `/admin/content/{contentId}/approve` | `content.approve` |
| POST | `/admin/content/{contentId}/publish` | `content.publish` |
| GET | `/admin/content/{contentId}/revisions` | `content.read_revisions` |

Approval and publication are separate server-authorized actions. Record author, reviewer, approver and publisher separately. Prevent a user from approving their own content unless a formally approved policy explicitly allows it.

### Reports, audit and exports
| Method | Route | Permission |
|---|---|---|
| GET | `/admin/reports/overview` | `reports.read_aggregate` |
| GET | `/admin/reports/products` | `reports.read_products` |
| GET | `/admin/audit-events` | `audit.read` |
| POST | `/admin/exports` | `exports.request` |
| GET | `/admin/exports/{exportId}` | Owner or `exports.read_all` |
| POST | `/admin/exports/{exportId}/cancel` | Owner or authorized admin |

Exports should normally be asynchronous, aggregate-first, private, time-limited and audited. Download links must be short-lived and authorized at download time.

## 8. Validation and workflow rules

- Validate all strings, lengths, enums, IDs, dates and nested objects on the server.
- Normalize text consistently; reject unexpected fields for sensitive write operations.
- Escape output in the client; never render untrusted values as HTML.
- Enforce valid state transitions on the server, not just in UI controls.
- Enquiry/support updates must verify record assignment or explicit broader permission.
- Content approval and publication must check workflow state and permission.
- Use transactions for multi-record changes.
- Use optimistic concurrency with `expectedVersion` or equivalent; return 409 on stale updates.
- Apply idempotency keys to retryable create/payment-like or job-creation writes where duplicate execution would cause harm.
- Make archive/delete operations explicit; avoid destructive hard deletes for business records without approved retention policy.

## 9. Audit requirements

Generate audit events on the server for authentication outcomes, role changes, assignment changes, record creation/update/archive, content approval/publication, exports, account suspension and security configuration changes.

Each event should include actor (if known), action, target, timestamp, outcome, request correlation ID and minimal allowlisted metadata. Do not log secrets, full request bodies, OTPs, tokens or unnecessary contact data. Ordinary application roles must not edit audit history.

## 10. Rate limits and abuse controls

Set endpoint-specific limits after expected traffic is understood. At minimum protect sign-in/recovery, role changes, search, export creation and file downloads. Return 429 with a safe retry hint. Monitor repeated denials and unusual export patterns. Do not disclose exact detection thresholds to public clients.

## 11. Test contract before production

- [ ] Unauthenticated requests to every protected route return 401.
- [ ] Authenticated users without permission receive 403 (or deliberately concealed 404).
- [ ] Record-level tests prove one agent cannot read or update another agent's assigned records.
- [ ] Role changes cannot be self-escalated or forged through request bodies.
- [ ] Invalid fields, oversized payloads and illegal workflow transitions are rejected.
- [ ] Stale updates return 409 without overwriting newer data.
- [ ] Repeated idempotent requests do not create duplicate records/jobs.
- [ ] Pagination cannot exceed the configured maximum.
- [ ] Rate limits and generic account/recovery errors are verified.
- [ ] Audit events are created for sensitive success and denial paths.
- [ ] Export access expires and unauthorized downloads are denied.
- [ ] Automated tests cover every role and sensitive route; independent security review is complete.

## 12. Release decision

No route in this document should be represented as implemented. Production work requires an approved role matrix, data schema, privacy/retention policy, vendor and cost review, secure backend, automated negative authorization tests, backup/restore verification and explicit Founder approval.

**Reminder:** This is a design contract only. It does not create a server, database, login, API, permissions or production-ready admin system.
