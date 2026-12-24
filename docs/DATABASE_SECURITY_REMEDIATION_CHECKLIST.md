# SMARTEJ TECHNOLOGIES — Database Security Remediation Checklist

**Target release:** 1 January 2027  
**Scope:** Documentation and verification gates for the PR #62 database/admin preview work.  
**Status:** Planning checklist only. No production database, Supabase project, live customer data, or deployment is authorized by this document.

## 1. Current evidence and boundaries

- PR #62 static checks passed.
- The PR workflow executed schema and selected RLS tests in an isolated PostgreSQL 16 environment with synthetic fixtures.
- Those results do **not** establish Supabase/PostgREST integration, production security, backup readiness, or operational readiness.
- The Admin Preview and Business Suite currently use browser/localStorage prototype behavior. They are not production SaaS services.
- Do not enter real customer data, real credentials, or secrets into prototype pages.

## 2. Critical database/API security gates

- [ ] Confirm the PostgREST exposed-schema configuration excludes the `private` schema.
- [ ] Verify private helper functions cannot be invoked directly through the public API.
- [ ] Review every SECURITY DEFINER function's owner and effective privileges; use a dedicated least-privilege owner where practical.
- [ ] Verify fixed search_path, schema-qualified object references, and safe function ownership.
- [ ] Audit table, schema, sequence, function, inherited, and database-wide default privileges.
- [ ] Confirm untrusted roles cannot create objects in schemas used by privileged functions.
- [ ] Verify RLS cannot be bypassed by application roles or function ownership.
- [ ] Check disabled-account behavior and ensure inactive users cannot retain unintended access.

## 3. Role and row-level access matrix

Test each role with positive and negative cases, using synthetic accounts and records:

- [ ] Founder
- [ ] Operations
- [ ] Agent
- [ ] Analyst
- [ ] Auditor
- [ ] Inactive user
- [ ] Unassigned user

Required checks:
- [ ] Cross-team records are not visible without explicit authorization.
- [ ] Agents can access only records assigned to them or explicitly permitted by policy.
- [ ] Analyst access is limited to an approved, narrowly scoped projection.
- [ ] Auditor access uses a redacted/read-only projection; no unnecessary raw enquiry, note, or secret access.
- [ ] Unassigned intake-queue behavior is explicit and tested.
- [ ] Client-side direct INSERT/UPDATE/DELETE remains denied wherever server-side workflows are required.

## 4. Audit/event integrity

- [ ] Record actor identity, action, timestamp, and approved metadata server-side.
- [ ] Write audit events transactionally with the operation they describe.
- [ ] Prevent client-side mutation or deletion of audit records.
- [ ] Apply a metadata allowlist; avoid logging passwords, tokens, or unnecessary personal data.
- [ ] Define retention, access, and incident-review procedures before production use.

## 5. Enquiry lifecycle consistency

- [ ] Define allowed statuses and valid transitions.
- [ ] Define reopen and reassignment rules.
- [ ] Define null-team intake-queue ownership and visibility.
- [ ] Set authoritative timestamps server-side (including updated_at behavior).
- [ ] Test duplicate submissions, idempotency, and concurrent updates.
- [ ] Ensure failed operations do not leave partial business or audit records.

## 6. Required test matrix

- [ ] Re-run isolated PostgreSQL schema and RLS tests after remediation.
- [ ] Add Supabase/PostgREST integration tests for exposed schemas and API-level authorization.
- [ ] Add direct helper-RPC denial tests.
- [ ] Test role permissions, inactive users, unassigned users, and cross-team isolation.
- [ ] Test concurrency, idempotency, and failure atomicity.
- [ ] Test backup creation and restore into an isolated environment.
- [ ] Document monitoring, alerting, incident ownership, and recovery steps.
- [ ] Complete Android/mobile manual QA, browser interaction QA, and accessibility QA separately.

## 7. Release acceptance record

| Gate | Current status |
|---|---|
| PR #62 static site checks | PASS |
| Isolated PostgreSQL/RLS tests in PR #62 workflow | PASS (synthetic isolated environment only) |
| Supabase/PostgREST integration | NOT TESTED |
| Production database security review | NOT TESTED |
| Backup/restore drill | NOT TESTED |
| Android/mobile manual QA | NOT TESTED |
| Full browser interaction QA | NOT TESTED |
| Accessibility QA | NOT TESTED |
| Production readiness | BLOCKED pending required gates |

Update this table only when verifiable test evidence exists. Do not mark a gate PASS based only on static checks or a plan.

## 8. Founder approval and ₹0 safeguards

This checklist does not authorize:
- Paid services, subscriptions, APIs, hosting, or spending.
- Creation or provisioning of a Supabase or production database project.
- Execution of SQL against any live or production database.
- Import or use of real customer data.
- PR merge, release deployment, or production migration.

Each such action requires separate, explicit founder approval with its exact scope. Continue using synthetic data and free/local checks only unless separately approved.

## 9. Completion rule

The database/security work is not complete until the relevant implementation is reviewed, the required tests pass in the intended environment, evidence is recorded, and the founder separately approves any consequential release action.
