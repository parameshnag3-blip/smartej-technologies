# SMARTEJ TECHNOLOGIES — Proposed Admin Database Schema

**Status:** Conceptual planning only — not implemented  
**Scope:** Future production admin backend  
**Budget:** ₹0 documentation phase; no vendor, paid service or database is selected.

## 1. Design boundaries

The current admin preview remains a static browser prototype using fictional sample data and localStorage. This schema is not a live database, migration, or authorization system. Never put real customer, employee, password, OTP, payment or confidential data into the preview.

Use a relational database as the initial logical model because the proposed modules have clear relationships and transactional workflows. The final engine and hosting choice require a separate cost, security, portability and legal review.

## 2. Conventions

- Use opaque UUID/ULID primary keys; do not expose sequential internal IDs.
- Store timestamps in UTC; render in the user's locale.
- Use explicit status enums or constrained reference tables, not arbitrary client strings.
- Add `created_at` and `updated_at` to mutable business records.
- Use soft deletion only where justified by recovery or legal needs; define purge schedules.
- Store secrets, passwords, OTPs and session tokens only in a vetted identity/session system, never in these business tables.
- Store file content in private object storage if later required; database rows should hold metadata and access references only.
- Every tenant/team/ownership scope must be checked by the API on every request.

## 3. Core identity and access tables

### `users`
| Field | Type / rule | Purpose |
|---|---|---|
| `id` | UUID primary key | Internal user identifier |
| `identity_subject` | Text, unique, not null | Subject identifier from chosen identity provider |
| `display_name` | Text, length-limited | Admin display name |
| `email` | Nullable normalized text | Only if required for workflow; avoid duplicate identity source |
| `phone` | Nullable normalized text | Only if required; protect as personal data |
| `status` | Enum: invited, active, suspended, closed | Account lifecycle |
| `created_at`, `updated_at` | UTC timestamps | Record lifecycle |

Indexes: unique `identity_subject`; optional unique normalized email/phone only if verified and actually used for identity. Do not index unnecessary personal data.

### `roles`
- `id` UUID primary key
- `code` unique stable value (for example, `founder_admin`, `operations_admin`, `product_manager`, `content_manager`, `support_agent`, `read_only_analyst`)
- `name`, `description`, `is_system_role`

### `permissions`
- `id` UUID primary key
- `code` unique stable permission key (for example, `enquiries.read_assigned`, `content.publish`, `users.assign_roles`)
- `description`, `risk_level`

### `role_permissions`
- `role_id` FK to roles
- `permission_id` FK to permissions
- Composite primary key (`role_id`, `permission_id`)

### `user_role_assignments`
- `id` UUID primary key
- `user_id` FK to users
- `role_id` FK to roles
- `scope_type` and nullable `scope_id` for approved team/record scope
- `assigned_by_user_id` FK to users
- `created_at`, nullable `expires_at`
- Indexes on (`user_id`, `scope_type`, `scope_id`) and `role_id`
- Constraint: no duplicate active assignment for the same user, role and scope.

Role assignments are not trusted from browser input. Server authorization resolves current permissions and scope on every protected request.

## 4. Business module tables

### `products`
- `id` UUID primary key
- `slug` unique normalized text
- `name`, `summary`, nullable `description`
- `status` enum: draft, active, archived
- `visibility` enum: private, public
- `created_by_user_id`, `updated_by_user_id` FKs to users
- `created_at`, `updated_at`
- Indexes: (`status`, `updated_at`), unique `slug`
- Do not store customer-specific data in product catalogue records.

### `enquiries`
- `id` UUID primary key
- `reference_code` unique human-readable non-secret reference
- `subject`, `message_summary` length-limited
- `source` constrained enum/reference
- `status` constrained enum: new, in_progress, waiting, resolved, closed
- `assigned_to_user_id` nullable FK to users
- `contact_name`, `contact_email`, `contact_phone` nullable; collect only what is necessary
- `created_at`, `updated_at`, nullable `resolved_at`
- Indexes: (`status`, `created_at`), (`assigned_to_user_id`, `status`), `reference_code`
- Access: assigned staff and explicitly authorized supervisors only; avoid broad contact exports.

### `support_tickets`
- `id` UUID primary key
- `reference_code` unique
- `subject`, `category`, `priority` constrained values
- `status` enum: open, in_progress, waiting, resolved, closed
- `assigned_to_user_id` nullable FK to users
- `requester_reference` nullable pseudonymous reference where feasible
- `created_at`, `updated_at`, nullable `resolved_at`
- Indexes: (`status`, `priority`, `created_at`), (`assigned_to_user_id`, `status`)
- Sensitive ticket body/attachments, if needed, should be separately permissioned and retained only as long as necessary.

### `content_items`
- `id` UUID primary key
- `slug` unique within language
- `language_code` constrained language code
- `title`, `body` or content reference
- `status` enum: draft, review, approved, published, archived
- `current_revision_id` nullable FK to content_revisions (add after table creation)
- `created_by_user_id`, `updated_by_user_id` FKs to users
- `created_at`, `updated_at`, nullable `published_at`
- Unique index (`language_code`, `slug`); index (`status`, `updated_at`)

### `content_revisions`
- `id` UUID primary key
- `content_item_id` FK to content_items
- `revision_number` positive integer
- `title_snapshot`, `body_snapshot` or immutable content reference
- `created_by_user_id` FK to users
- `created_at`
- Unique constraint (`content_item_id`, `revision_number`)
- Approval metadata: `reviewed_by_user_id`, `reviewed_at`, `approval_status`, `review_note` with length limit
- Publication metadata: `published_by_user_id`, `published_at`
- Index (`content_item_id`, `created_at`)

Revision rows should be append-only to ordinary content editors. A new edit creates a new revision; approval and publication are separate permission-checked actions.

## 5. Audit and export tables

### `audit_events`
- `id` UUID primary key
- `occurred_at` UTC timestamp assigned by server
- `actor_user_id` nullable FK to users (null for system/anonymous events)
- `action_code` constrained event key
- `target_type`, nullable `target_id`
- `outcome` enum: success, denied, failure
- `request_id` correlation identifier
- `safe_metadata` structured allowlisted metadata only
- Indexes: (`occurred_at`), (`actor_user_id`, `occurred_at`), (`target_type`, `target_id`)
- Never include passwords, OTPs, access tokens, full payment data or unnecessary personal data.
- Ordinary admin users must not update or delete audit events. Use separate restricted retention/purge operations with their own audit trail.

### `export_jobs`
- `id` UUID primary key
- `requested_by_user_id` FK to users
- `purpose` required, length-limited
- `export_type`, `status` constrained values
- `filter_summary` allowlisted metadata, no raw sensitive query payload
- `result_object_key` nullable private storage reference
- `expires_at`, `created_at`, nullable `completed_at`
- `audit_event_id` FK to audit_events
- Indexes: (`requested_by_user_id`, `created_at`), (`status`, `expires_at`)
- Exports must be permission-gated, minimized, time-limited and logged. Prefer aggregate-only exports unless a separately approved use case requires record-level data.

## 6. Relationships at a glance

- users ↔ roles through user_role_assignments
- roles ↔ permissions through role_permissions
- users → products/enquiries/support_tickets/content_items as creator, updater or assignee
- content_items → content_revisions (one-to-many)
- content_items → current content_revisions (optional pointer)
- users → audit_events as actor
- users → export_jobs as requester; export_jobs → audit_events

Use foreign keys and deliberate delete behavior. Prefer restricting deletion of referenced users and replacing active accounts with a closed/suspended state. Do not cascade-delete audit history.

## 7. Tenant and ownership scope

The first release may be single-organization, but the schema must not assume that a user can see every record. If multiple organizations or client workspaces are introduced, add an explicit `organizations` table and `organization_id` to every tenant-owned record and relevant assignment. Enforce tenant scope in database policies where supported and in every API query. Never infer scope from a client-supplied organization ID alone.

## 8. Data minimization, retention and deletion

Before implementation, create a field-level data inventory that records purpose, sensitivity, owner, permitted roles, retention period and deletion method. Keep enquiry contact details only for the documented business purpose and period. Define separate retention for support attachments, content revisions, audit events and exports. Expire export files automatically. Legal holds and statutory obligations require qualified review; do not invent retention periods in code.

## 9. Integrity, migrations and operations

- Apply schema changes through version-controlled, reviewed migrations.
- Test migrations against disposable synthetic data before production.
- Add foreign keys, uniqueness, check constraints and transaction boundaries for workflow changes.
- Use optimistic concurrency (for example, an integer `version` column or `updated_at` check) to prevent silent overwrites.
- Back up before risky migrations; verify rollback/forward-recovery procedures.
- Keep development, test and production data isolated.
- Use synthetic data in all current tests and previews.
- Document indexes from measured query patterns; avoid premature indexes on personal fields.
- Verify backup restoration before production and periodically thereafter.

## 10. Implementation gates

- [ ] First production module and workflow approved.
- [ ] Role/permission matrix and record ownership rules approved.
- [ ] Data inventory, purpose, privacy notice, retention and deletion approved.
- [ ] Database vendor and hosting evaluated for security, exportability, cost and lock-in.
- [ ] Migrations, access policies and negative authorization tests implemented.
- [ ] Backup and restore tested.
- [ ] Security review completed and high/critical issues resolved.
- [ ] Founder explicitly approves any recurring cost and production release.

**Reminder:** This document is a proposed logical schema only. No database, tables, API, authentication, access policies or production data storage have been created by writing this document.
