# Admin Data Schema and Authorization Matrix

**Status:** Design specification only — not deployed SQL, not a live database, and not a production security certification.  
**Provider candidate:** Supabase PostgreSQL in Mumbai, subject to the proof-of-concept and review documented in `docs/SECURE_BACKEND_PROVIDER_EVALUATION.md`.

## 1. Design principles

- Deny by default; grant only the minimum required access.
- Authenticate with a managed identity provider. Never store passwords or auth tokens in application tables.
- Use UUID primary keys and UTC timestamps.
- Keep public website content separate from private drafts and admin records.
- Treat role claims in a browser as untrusted; authorization must be enforced in the database and trusted server functions.
- No customer data until privacy, retention, backup, access-control and security gates pass.
- Use synthetic records in development and staging.

## 2. Proposed logical tables

| Table | Purpose | Key fields (initial proposal) |
|---|---|---|
| `admin_profiles` | Minimal profile linked to auth identity | `user_id` (PK/FK to auth user), `display_name`, `account_status`, `created_at`, `updated_at` |
| `admin_roles` | Controlled role catalogue | `id`, `role_key` (unique), `description` |
| `admin_user_roles` | Role assignments | `user_id`, `role_id`, `assigned_by`, `assigned_at`; unique pair |
| `enquiries` | Prospective customer requests | `id`, `name`, `email`, `phone`, `message`, `source`, `consent_status`, `status`, `assignee_id`, timestamps |
| `products` | Product catalogue and release state | `id`, `slug` (unique), `name`, `description`, `category`, `visibility`, `release_state`, timestamps |
| `content_pages` | Website content metadata and current approved version pointer | `id`, `slug` (unique), `language`, `publication_state`, `current_revision_id`, timestamps |
| `content_revisions` | Immutable content revision history | `id`, `page_id`, `body`, `created_by`, `reviewed_by`, `reviewed_at`, `created_at` |
| `support_tickets` | Support issue tracking | `id`, `requester_ref`, `category`, `priority`, `status`, `assignee_id`, timestamps |
| `support_messages` | Ticket conversation records | `id`, `ticket_id`, `author_id`, `body`, `created_at` |
| `audit_events` | Security and privileged-action history | `id`, `actor_id`, `action`, `target_type`, `target_id`, `safe_metadata`, `created_at` |

The exact personal-data fields, retention periods, deletion/anonymization rules and requester identity model must be agreed before implementation. Do not collect phone or email unless required for a documented enquiry workflow. Do not put message bodies, tokens, secrets or unnecessary personal details in audit metadata.

## 3. Role keys

- `founder_super_admin`
- `operations_admin`
- `product_manager`
- `content_manager`
- `support_agent`
- `readonly_analyst`

Role assignment and suspension are privileged operations. Only the Founder/Super Admin may grant or revoke roles. Never allow a user to grant themselves a role.

## 4. Initial permission matrix

Legend: **Own** = only assigned/owned records; **Scoped** = only module records needed for the role; **Aggregate** = approved non-identifying summaries; **No** = no access.

| Resource / action | Founder | Operations | Product | Content | Support | Analyst |
|---|---|---|---|---|---|---|
| View admin overview | Full | Scoped | Scoped | Scoped | Scoped | Aggregate |
| View/manage enquiries | Full | Scoped | No | No | No | Aggregate |
| Manage product catalogue | Full | No | Scoped | No | No | Aggregate |
| Draft/review/publish content | Full | No | No | Scoped; publish only if explicitly approved | No | No |
| View/manage support tickets | Full | Scoped | No | No | Own | Aggregate |
| View support messages | Full | Scoped | No | No | Own | No |
| Manage team and roles | Full | No | No | No | No | No |
| Read audit events | Full | No | No | No | No | No |
| Export personal data | Restricted, logged | No by default | No | No | No | No |
| Change security settings | Full, logged | No | No | No | No | No |

The Founder role should still use MFA and explicit confirmation for destructive/export actions. Avoid routine use of a highly privileged account.

## 5. Row-level policy intent

These are policy requirements, not executable SQL:

1. Anonymous users: no access to any admin table.
2. Authenticated users without an active admin profile and approved role: no access.
3. Role membership must be read from trusted database records or trusted server-validated claims, never a client-supplied role field.
4. Enquiry reads/updates: Founder full; Operations only within the assigned operational scope.
5. Product writes: Founder and Product Manager only.
6. Content drafts/revisions: Founder and Content Manager; publication transition must be a trusted server-side action with approval checks.
7. Support tickets/messages: Founder and Operations within scope; Support Agent only assigned tickets.
8. Analyst: approved aggregate views only; no direct access to contact fields or message bodies.
9. Audit events: append-only for application roles; no update/delete through normal admin APIs. Only tightly controlled retention process may purge under approved policy.
10. Role assignment, account suspension, exports and destructive operations: trusted server-side function, MFA/step-up verification where supported, explicit audit event.
11. All exposed tables must have RLS enabled and explicit grants reviewed. RLS alone is not sufficient if table privileges or security-definer functions are misconfigured.
12. Public enquiry submission, if enabled, must use a narrowly scoped server-side endpoint with validation, rate limiting, spam protection and no public table read access.

## 6. Integrity and lifecycle constraints

- Unique, normalized product and content slugs.
- Foreign keys for role assignments, ticket messages and content revisions.
- Check constraints for enumerated states, priorities and account status.
- Use transactions for multi-table changes.
- Content revisions are immutable; publishing changes a controlled pointer/state and records who approved it.
- Audit events are written by trusted server-side code; never accept actor identity from a client payload.
- Hard deletion of enquiries/tickets is disabled by default until retention and legal requirements are defined; use approved archival/anonymization workflow.
- Validate all inputs server-side and impose size limits on user-supplied text.

## 7. Required security tests before any real data

- Anonymous SELECT/INSERT/UPDATE/DELETE denied on every admin table.
- Authenticated user with no admin role denied.
- Each role tested against every row in the permission matrix.
- Support Agent cannot read another agent's unassigned tickets.
- Analyst cannot query names, email, phone or message bodies.
- Product Manager cannot change roles or publish website content.
- Content Manager cannot edit role assignments or access enquiries.
- Operations Admin cannot access security settings or export personal data.
- Client-supplied role escalation attempts are denied.
- Direct API/database requests cannot bypass UI restrictions.
- Audit events cannot be edited/deleted by ordinary admins.
- Restore from encrypted backup succeeds in an isolated environment.
- All tests run against staging with synthetic data and are retained as release evidence.

## 8. Implementation order

1. Confirm data minimization, retention, legal basis/notices and role workflows.
2. Create development/staging environments only.
3. Apply version-controlled migrations for identity/profile and role tables.
4. Implement role checks and RLS policies; test deny cases first.
5. Add enquiries and products with server-side validation and audit events.
6. Conduct independent security review and backup/restore drill.
7. Only then consider a limited pilot and production data.

**Release gate:** This specification does not authorize provisioning a production backend or collecting customer information. The current GitHub Pages admin preview remains a public, illustrative static page.
