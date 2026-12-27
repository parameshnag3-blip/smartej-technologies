# Admin Dashboard ↔ Business Suite Data Boundary

**Status:** Architecture and QA note only. No synchronization is implemented or approved.
**Review date:** 2026-12-27
**Scope:** `v2/admin-preview.html` and `v2/products.html`
**Data policy:** Use fictional test data only. Do not enter real customer, employee, financial, credential, or confidential business data in either preview.

## 1. Current implementation — two separate browser stores

Static source inspection confirms that the Admin Dashboard preview and Business Suite use different localStorage namespaces:

| Surface | Browser storage key(s) | Example data domains |
|---|---|---|
| Admin Dashboard preview | `smartej_admin_product_demo_v1`, `smartej_admin_enquiry_demo_v1`, `smartej_admin_support_demo_v1`, `smartej_admin_content_demo_v1`, `smartej_admin_team_demo_v1`, `smartej_admin_audit_demo_v1`, `smartej_admin_billing_demo_v1`, `smartej_admin_customer_demo_v1` | Demo products, enquiries, support tickets, content, team labels, illustrative audit events, billing and customers |
| Business Suite | `smartej_business_suite_v1` | Invoices, stock, transactions, customers and stock movements |

**Finding:** These are independent browser-local datasets. There is no verified automatic synchronization, shared database, common identity, or cross-surface transaction. Similar labels or matching customer names do not establish that records are linked. Clearing one surface's storage does not constitute a coordinated deletion in the other.

The Admin Dashboard's team/role labels and audit entries are illustrative browser state. They do not grant access, enforce permissions, or provide tamper-resistant audit evidence. Business Suite records are also browser/device-local and are not cloud-backed.

## 2. Required current-use boundary

Until a separately reviewed backend is implemented:

- Treat both surfaces as independent demonstrations, not connected business systems.
- Use synthetic records only; never copy live customer or employee data into either preview.
- Do not infer that an invoice, customer, enquiry, stock item, or payment in one surface exists in the other.
- Do not promise multi-device access, team collaboration, cloud backup, real-time updates, or cross-module reporting.
- Do not add a browser-side script that copies one localStorage namespace into the other. Such copying would create ambiguous ownership, stale records, accidental overwrites, and no enforceable authorization.
- Keep demo audit events clearly marked as editable, browser-only illustrations; do not use them for compliance or incident investigation.

## 3. Future integration boundary — design requirements, not implementation approval

Any future connection must use a trusted backend as the source of truth. The browser must not write directly to privileged tables or to an authorization projection.

Before implementation, define and approve:

1. **Canonical entities and IDs:** stable server-generated IDs for customers, invoices, products, stock movements, enquiries and support tickets. Do not join records by display name, phone number, SKU text, or array position.
2. **Ownership and scope:** which organization/team owns each record; who can read, create, update, export, archive and delete it; how inactive users and removed memberships lose access.
3. **Source of truth:** identify the authoritative record for every shared field. Define conflict resolution, version checks, idempotency keys, duplicate-submit handling, retries and deletion/tombstone behavior.
4. **Trusted write path:** authenticated server-side operations with least-privilege grants, server-derived actor identity, validation and transactionally written audit events. UI role labels are never authorization.
5. **Privacy and minimization:** only transfer fields required by the destination workflow. Keep credentials, OTPs, payment secrets and unnecessary personal data out of logs and projections.
6. **Migration and consent:** explicit, reviewed import/migration plan; backup and restore rehearsal; retention/deletion rules; rollback plan; no silent import from localStorage.
7. **Reporting semantics:** define whether reports use invoices, recorded transactions, stock movements or another canonical ledger. Prevent double-counting invoice-linked transactions.

The authorization-projection design and SQL drafts elsewhere in the repository are candidates only. They are not a deployed backend and must not be executed against production data without separate approval and independent review.

## 4. Minimum acceptance tests before any sync claim

Run only in a disposable environment with synthetic fixtures, after the backend design and implementation are approved.

- Create a record in each surface and prove no cross-surface visibility exists until an explicit backend integration is enabled.
- Verify tenant/team isolation for every read, write, export and delete operation.
- Verify unauthenticated, inactive, removed-member and insufficient-role requests fail closed.
- Verify changing a client-side role label or localStorage value never changes server permissions.
- Verify duplicate requests are idempotent and concurrent edits produce a defined conflict rather than silent overwrite.
- Verify source record and any authorization projection/audit event commit or roll back atomically.
- Verify invoice-linked financial records are counted once in reports.
- Verify export, backup, restore, retention and deletion behavior, including failed and interrupted operations.
- Verify no secrets or unnecessary personal data appear in logs, error responses or authorization projections.
- Complete desktop and Android browser QA, including offline/reconnect, storage clearing, refresh and multi-device scenarios.

## 5. Release wording

Safe current wording:

> Admin Dashboard Preview and Business Suite are separate browser-based tools. Their sample records do not synchronize. They are not connected to a shared account, secure backend, or cloud database.

Do not describe the two tools as an integrated admin/business platform until the backend, authorization, data synchronization, audit, recovery and runtime acceptance gates have all passed.

## Review disposition

**Keep synchronization unimplemented.** This note records the observed boundary and the required gates; it does not authorize database provisioning, SQL execution, production data migration, paid services, merge, or deployment.
