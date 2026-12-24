# SMARTEJ TECHNOLOGIES — Database Security Source Audit

**Review date:** 2026-12-24  
**Scope:** Repository source review of the current admin PoC SQL and related security documents.  
**Environment:** No live database or Supabase project accessed. Synthetic CI only.  
**Decision:** NOT APPROVED for production database use.

## Executive result

The repository contains a useful draft schema and passing isolated CI fixtures, but the draft is not a production-ready database migration. The audit below is a source-level risk register, not a penetration test or certification.

## Confirmed design elements in the draft

- Role enum: founder_admin, operations_admin, enquiry_agent, read_only_analyst, auditor.
- Team membership and team-scoped enquiries.
- Enquiry status/version fields and basic data constraints.
- Enquiry notes and audit-event tables.
- A private schema intended for policy helper functions.
- A trigger to maintain enquiry updated_at.
- Comments explicitly prohibit running the draft without separate cloud-provisioning approval.

## Findings and required actions

### DB-01 — Migration is still a design draft (BLOCKER)
No evidence that the complete schema has been applied and tested in a disposable Supabase project. Do not run against production.
**Required:** Create a reproducible disposable migration harness, apply every migration from an empty database, and capture schema/version evidence.

### DB-02 — Function ownership and migration actor (BLOCKER)
A dedicated least-privileged function owner is discussed in comments, but the real migration procedure and resulting ownership/effective privileges have not been demonstrated.
**Required:** Explicitly provision a NOLOGIN owner in the disposable environment; assign only required privileges; verify owner and inherited/effective privileges after migration. Do not grant BYPASSRLS or ownership of business tables as a shortcut.

### DB-03 — RLS helper dependency and recursion (BLOCKER)
The initial helper design reads authorization tables whose policies can call those helpers. The projection-table candidate is a safer direction, but CI fixture success alone does not prove the full schema and all role paths.
**Required:** Reproduce every policy and helper in a disposable database; test all identities and negative cases; prove no recursion and fail-closed behavior. Verify projection synchronization cannot be modified by clients and stale/missing projections deny access.

### DB-04 — PostgREST exposure (PARTIAL)
A disposable PostgREST CI fixture passed: the synthetic public endpoint worked and tested private RPC/schema routes returned 404. This does not verify a real Supabase project's exposed-schema configuration, JWT roles, every helper function, or real RLS reads.
**Required:** Keep live API disconnected. In a disposable target-like environment, test all helper RPC names for anon/authenticated callers and verify the actual exposed-schema allowlist.

### DB-05 — Effective privileges inventory (OPEN)
No complete inventory is recorded for direct/inherited grants, memberships, schema/table/sequence ACLs, function EXECUTE, default privileges, object ownership, and migration actor.
**Required:** Generate a machine-checked privilege matrix for every role and object; fail on unexpected access.

### DB-06 — Trigger function review (OPEN)
The updated_at trigger function exists in the draft. Ownership, trigger-only invocation assumptions, effective privileges, and absence of an exposed RPC route still need explicit verification.
**Required:** Verify owner, search_path hardening, trigger behavior, update paths, and API exposure in the disposable environment.

### DB-07 — Trusted write endpoints and audit integrity (OPEN)
The schema comments describe intended append-only audit behavior, but a table alone is not tamper-proof. Authorization, atomic audit writes, concurrency, and rollback behavior need testing.
**Required:** Test write functions, invalid status transitions, stale versions, concurrent updates, rollback, and audit-event atomicity. Client roles must not directly mutate protected records or audit rows.

### DB-08 — Data privacy, retention and recovery (OPEN)
No approved data-retention/deletion schedule, backup restore evidence, incident process, or legal review has been completed.
**Required:** Define data minimization, purpose, retention/deletion, access review, backup/restore, monitoring, and incident handling before any real data.

## Existing synthetic CI evidence (2026-12-24)

- PostgREST negative fixture push run 51624680526 and PR run 51624687621: PASS.
- RLS projection candidate PR run 51624687663: PASS.
- SECURITY DEFINER owner verification PR run 51624687629: PASS.
- Static site checks PR run 51624687643: PASS.

All above are synthetic/disposable tests. They do not certify production schema, Supabase Auth, actual project configuration, real user data, or complete application authorization.

## Release gates

- [ ] Empty-database migration replay succeeds in disposable Supabase/PostgreSQL.
- [ ] Full-schema RLS positive and negative tests pass for every role.
- [ ] Helper owner and complete effective-privilege audit pass.
- [ ] Projection sync is trusted, atomic, and fail-closed.
- [ ] All private RPC routes denied to anon/authenticated through target-like PostgREST.
- [ ] Trigger and write-function behavior reviewed.
- [ ] Audit atomicity, concurrency, rollback, and tamper-resistance reviewed.
- [ ] Backup restore, retention/deletion, monitoring, incident response and privacy review completed.
- [ ] Independent security review completed.
- [ ] Founder separately approves provisioning, API connection, migration, merge, and deployment.

**Final status: NOT APPROVED. Continue source review and synthetic testing only.**
