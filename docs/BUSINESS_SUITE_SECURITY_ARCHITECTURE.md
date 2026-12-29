# SMARTEJ Business Suite — Security Architecture & Threat Model

**Document status:** Design proposal only; not a security certification or production implementation.  
**Current product:** Static, browser-local prototype in `v2/products.html`.  
**Budget:** ₹0-first. No paid provider, backend, hosting tier, or production data migration is authorized by this document.

## 1. Current security boundary

The current application runs in the visitor's browser. Records are stored in that browser's local storage. There is no user account, organization boundary, server-side database, cloud backup, authentication, or authorization layer. Anyone with access to the same unlocked browser profile may be able to view or alter its local records.

The current application must therefore be described as a local prototype, not a secure multi-user business system. Users should enter synthetic or non-sensitive sample records only and export their own backup files.

## 2. Assets and data classification

| Asset | Examples | Required handling |
|---|---|---|
| Business records | Customers, invoices, stock, transactions | Treat as confidential; avoid real customer data in prototype |
| Authentication material | Passwords, sessions, recovery tokens | Not present in prototype; never place secrets in browser code or Git |
| Financial calculations | GST estimate, invoice total, Profit Planner | Validate server-side before any future authoritative use |
| Backups and exports | JSON backup, CSV transactions | User-controlled files; validate on import and protect exports from formula injection |
| Audit evidence | Login, record changes, exports, restore events | Not present in prototype; future backend must record security-relevant actions |

## 3. Threat model and present controls

| Threat | Current mitigation | Remaining limitation |
|---|---|---|
| Script injection through names/notes | Escape user-provided text before inserting it into HTML; use textContent for calculated messages | Browser-level security review and automated XSS regression tests still required |
| CSV formula injection | Prefix risky text cells before CSV export | Test with spreadsheet applications before relying on exports |
| Malformed or tampered backup | File-size/schema checks, unique IDs, invoice/transaction linkage checks, stock movement reconciliation, confirm before replacement | Browser export/import round-trip and adversarial fixture testing remain release gates |
| Accidental overwrite | Explicit confirmation before restoring; invalid data rejected before replacement | No versioned server backup or recovery service |
| Browser storage unavailable/full | Save failures are reported and records are not silently treated as saved | Local storage can be cleared by the user/browser; no automatic cloud recovery |
| Shared device/profile | UI discloses local-browser storage | No identity or per-user access isolation |
| Unauthorized remote access | No server or remote data endpoint exists | No remote multi-user capability; future backend needs full access-control design |
| Dependency compromise | Keep the current client small and avoid adding paid integrations | Dependency inventory, pinning, update policy and supply-chain review still required |

## 4. Proposed future roles and permissions

This matrix is a starting design. Roles must be enforced by the server for every request; hiding a button in the browser is not authorization.

| Capability | Owner | Admin | Staff | Viewer |
|---|---:|---:|---:|---:|
| View organization records | Yes | Yes | Assigned scope | Yes |
| Create invoices / transactions | Yes | Yes | If granted | No |
| Edit records | Yes | Yes | Own/assigned records | No |
| Delete or void financial records | Yes | Limited, audited | No | No |
| Manage users and roles | Yes | Limited, audited | No | No |
| Export organization data | Yes | If granted, audited | No by default | No |
| Restore a full backup | Yes, re-authentication | No by default | No | No |
| Change billing / subscription | Yes | No | No | No |

## 5. Required backend architecture before multi-user release

1. **Identity:** Use a maintained authentication provider or a reviewed first-party identity service. Require verified email/phone, secure recovery, session expiry, and multi-factor authentication for privileged roles where supported.
2. **Tenant isolation:** Every business record must carry an organization identifier. Derive tenant scope from the authenticated session on the server; never trust a client-supplied organization ID.
3. **Authorization:** Check role and record ownership on every read/write/export/restore endpoint. Default deny. Add negative tests for cross-tenant access and privilege escalation.
4. **Validation:** Recalculate invoice, tax and report totals on the server using decimal-safe arithmetic. Treat browser calculations as previews only.
5. **Audit trail:** Append-only events for login, role changes, record create/update/delete, exports, backup restore and sensitive settings changes. Do not log passwords, tokens or unnecessary personal data.
6. **Data protection:** TLS in transit; managed encryption at rest; least-privilege database credentials; secrets in a managed secret store; retention and deletion procedures documented.
7. **Backups:** Encrypted, access-controlled backups with retention policy, integrity checks, restore rehearsals and documented recovery objectives.
8. **Abuse controls:** Rate limits, request size limits, CSRF protections where cookie sessions are used, secure headers, monitoring and incident response.
9. **Privacy:** Publish a clear privacy notice, purpose/retention schedule, user access/export/deletion process, and vendor/data-processing review before collecting real customer information.
10. **Operational readiness:** Dependency/SBOM review, vulnerability scanning, independent security review, incident contacts, and rollback plan.

## 6. Mandatory negative security tests

- User A cannot read, update, delete, export or restore User B's organization data.
- Staff cannot grant roles, delete financial records, or restore full backups.
- Changing record or organization IDs in browser requests does not bypass authorization.
- Unauthenticated requests cannot access protected data.
- Invalid amounts, dates, IDs, tax rates and oversized payloads are rejected server-side.
- HTML/script payloads remain inert in every user-controlled field and exported document.
- Backup restore cannot inject foreign-tenant records or silently overwrite data on validation failure.
- Audit events are generated for privileged actions without leaking secrets.

## 7. Go-live gates

No production backend or paid service should be created until the founder separately approves:
- provider and architecture choice;
- estimated monthly and one-time costs;
- data collected and privacy terms;
- role/permission matrix;
- threat model and security review;
- migration and backup/restore rehearsal;
- deployment and rollback plan.

**Current decision:** keep the Business Suite browser-local and sample-data-only. This document does not authorize production use, paid activation, collection of real customer data, or deployment.
