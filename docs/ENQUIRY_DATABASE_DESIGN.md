# Enquiry Database Design

**Status:** Conceptual design for Founder review; not implemented.
**Budget:** Documentation only, ₹0. No database, vendor, paid plan or production data is approved.

## 1. Design principles
- Keep enquiry data minimal and separate private contact details from broadly visible workflow metadata.
- Enforce authorization in the service layer for every read/write; database row-level controls are an additional safeguard, not a substitute.
- Use opaque IDs, UTC timestamps, explicit lifecycle state, optimistic concurrency and auditable changes.
- Store no passwords, payment credentials, Aadhaar or unnecessary sensitive information in enquiry records.
- Define retention, deletion, backups and legal basis before production.

## 2. Logical entities
| Entity | Purpose | Key fields (conceptual) |
|---|---|---|
| enquiries | Core workflow record | id, reference_code, category, subject, message, status, team_id, assigned_user_id, version, created_at, updated_at, resolved_at, closed_at |
| enquiry_contacts | Restricted contact information | enquiry_id, contact_method, contact_value_encrypted, display_mask, created_at |
| enquiry_notes | Internal-only notes | id, enquiry_id, author_user_id, body, created_at, visibility |
| enquiry_status_history | State transition history | id, enquiry_id, from_status, to_status, actor_user_id, reason_code, created_at |
| teams | Organizational scope | id, name, active, created_at |
| users | Identity reference only | id, status, created_at; identity credentials remain with approved identity provider |
| team_memberships | User-to-team scope | team_id, user_id, membership_role, active, valid_from, valid_until |
| role_assignments | Role grants | user_id, role_id, scope_type, scope_id, granted_by, expires_at |
| audit_events | Security and business audit | id, actor_id, action, target_type, target_id, outcome, request_id, occurred_at, metadata_minimal |

## 3. Relationships and constraints
- One enquiry may have zero or one active contact record; contact retention can differ from the enquiry record.
- One enquiry may have many notes and status-history entries.
- Each enquiry may be assigned to one active user and one team, or remain unassigned in an authorized intake queue.
- Team membership and role grants must have explicit scope and validity; inactive/expired grants confer no access.
- Use foreign keys for relational integrity and restrictive delete behavior for audit-referenced entities.
- Enquiry IDs and public reference codes must be generated server-side with sufficient unpredictability; do not expose database sequence IDs.
- Enforce valid status values, bounded field lengths, non-empty normalized subject/message, and positive version values.
- Use a transaction to update current status and append status history/audit event atomically.
- Never hard-delete audit events through ordinary application workflows.

## 4. Indexes and query patterns
- Unique index on enquiries.id and reference_code.
- Composite index on (team_id, status, updated_at) for team queues.
- Composite index on (assigned_user_id, status, updated_at) for agent queues.
- Index on (created_at, id) for stable date-based pagination.
- Index on enquiry_notes(enquiry_id, created_at); notes remain separately permission-checked.
- Index on audit_events(target_type, target_id, occurred_at) and (actor_id, occurred_at).
- Add indexes only after query review; avoid indexing raw contact values or message text by default.

## 5. Privacy, encryption and retention
- Store contact values separately from general enquiry data and encrypt them at rest using managed key handling.
- Use TLS in transit; secrets and keys must never be committed to Git or embedded in client code.
- Mask contact values in list responses; return full values only to roles with an explicit need.
- Avoid full message/contact contents in audit metadata, logs, analytics and error reports.
- Set retention/deletion periods by data category after legal/privacy review. Support deletion or irreversible anonymization where legally permitted.
- Document backup retention and how deletion requests propagate to backups/replicas.
- Do not enable attachments in the initial slice; attachments need separate malware, storage, access and retention design.

## 6. Transactions and concurrency
- Use a monotonically increasing version field or ETag for edits; reject stale writes with a conflict response.
- Assignment and state transition operations must lock or compare-and-swap the current record within a transaction.
- A state transition must atomically update enquiry state, increment version and append history/audit events.
- Idempotency keys should be scoped to actor/action and have bounded retention for retryable create/assignment requests.
- Use UTC server timestamps and stable cursor pagination to avoid duplicate/missing rows during paging.

## 7. Tenant/team isolation
- Every query must include an authorization scope derived from the authenticated server-side identity.
- Do not trust team_id, assigned_user_id, role, user_id or scope values supplied by the client without server-side validation.
- A missing or ambiguous scope must fail closed.
- Consider database row-level security only after choosing a database and validating connection-pool/session context isolation.
- Administrative break-glass access, if approved, must be time-limited, justified, separately audited and reviewed.

## 8. Migration and backup
- Version schema migrations, review them, and test forward/rollback behavior on synthetic data.
- Use least-privilege database accounts and separate migration credentials from runtime credentials.
- Encrypt backups, restrict restore access and test restoration before launch.
- Verify backup retention, recovery point/time objectives and deletion propagation before collecting real data.
- Never seed production with personal data from development or browser-preview localStorage.

## 9. Definition of ready
Before implementation, Founder must approve final fields, actors/roles, team scope, retention, privacy notice, data location, database/vendor, cost ceiling and operational owner. A security reviewer must validate the authorization and isolation model. This document is not a production schema or deployment instruction.