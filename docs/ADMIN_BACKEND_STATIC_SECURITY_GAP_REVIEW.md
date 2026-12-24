# Admin Backend Static Security Gap Review

**Review date:** 2026-12-21  
**Scope:** Static review of `supabase/poc_schema_design.sql`, `docs/SUPABASE_POC_SCHEMA_REVIEW.md`, workflow API design and security test specification.  
**Status:** Source-only review; no SQL was executed, no cloud project exists, and no runtime tests were run. This is not a security certification.

## Executive result

**Decision: Do not provision or connect this schema yet.** The draft correctly blocks client-side writes to protected workflow tables, but the current read policies are too broad for Auditor access and need further hardening before any database execution.

## Historical findings from the initial 2026-12-21 source review

**Important status correction (2026-12-24):** The findings in this section describe the earlier SQL draft, not the current branch head. The current draft was re-reviewed below and the Auditor raw-table access path was removed at source level. Do not use the historical findings below as a statement of current SQL behavior; the follow-up section records current status and remaining gates.

### Historical critical finding — Auditor could read unredacted enquiry and note content

- `public.can_access_enquiry(team_id, assigned_to)` returns true for every active user whose role is `auditor`, without team scoping.
- The same helper is used by the `scoped enquiry read` policy. Because the enquiry table contains submitter name, contact value and message, an Auditor can read those fields.
- The `scoped internal note read` policy calls the same helper, so Auditor can also read internal notes.
- The API design and test specification say Auditor access must be redacted, but the SQL does not implement that requirement.

**Required fix before execution:** Remove Auditor from the general enquiry-access helper. Provide Auditor access only through a dedicated, explicitly approved redacted view or reporting function that exposes a minimal allowlist of fields. Do not grant Auditor access to `enquiry_notes` unless separately approved. Add tests proving contact fields, message body and internal notes are inaccessible.

### Historical high finding — Auditor audit-event policy had no team or field scope

- The audit-event policy permits any active Auditor to select all audit events.
- The audit table's `metadata` JSON can contain sensitive values unless every writer enforces a strict allowlist.

**Required fix:** Scope audit records to explicitly authorized teams and expose a redacted projection. Enforce safe metadata keys and values in trusted write code; do not rely on UI hiding fields.

### High — Security-definer helper functions need privilege review (still open)

- The schema creates multiple `SECURITY DEFINER` functions. A fixed empty `search_path` is a useful safeguard, but it is not a complete review.
- PostgreSQL functions commonly receive EXECUTE permission for PUBLIC by default unless explicitly revoked. These helpers should not accidentally become general-purpose callable interfaces.
- The function owner, schema/table privileges, RLS interaction, and exact execute grants have not been verified.

**Required fix:** In a disposable test database, explicitly revoke default PUBLIC execution where appropriate, grant only required execution to intended roles, use a least-privileged owner, and test helper invocation as anon/authenticated users. Review with a PostgreSQL/Supabase security specialist before production.

### Historical medium finding — Disabled users could read own profile and membership metadata

- The own-profile SELECT policy checks only `user_id = auth.uid()`; it does not require `active = true`.
- The own-membership branch similarly allows a user to read their own membership row without checking active profile status.
- This does not by itself grant enquiry access, but it weakens the stated disabled-account behavior and should be aligned with the policy.

**Required fix:** Require an active profile for all ordinary authenticated read paths, including self-profile and membership metadata, and test disabled/stale sessions.

### Medium — Read-only analyst role has no defined policy (denied by default; purpose still open)

- `read_only_analyst` exists in the enum but has no explicit read policy or documented field scope.
- The role should remain denied by default until its purpose, team scope and field allowlist are approved.

**Required fix:** Keep denied until the Founder approves a concrete use case and a least-privilege projection.

### Medium — Team and membership directory visibility may be broader than needed (needs full-schema verification)

- Active team members can read membership rows for their team; Auditor can read all teams and memberships.
- This may expose staff directory information unnecessarily.

**Required fix:** Confirm whether users need all team-member identities. Prefer self + authorized team roster only, with Auditor access through an approved aggregate/redacted view.

### Historical medium finding — Workflow state model and null-team semantics were unresolved

- The SQL enum includes `closed` and `reopened`, while the workflow API draft treats Resolved -> Open as reopening and says closed/archived states await retention approval.
- The SQL check requires a resolution reason for `closed`, but there is no explicit close transition policy.
- `updated_at` has no trigger in the draft; future writes must set it server-side.
- `team_id` is nullable, but the team assignment/ownership rules for null-team enquiries are not defined.

**Required fix:** Reconcile statuses and allowed transitions before migrations. Define whether `reopened` is a status or an event, prohibit unassigned/null-team records except a controlled intake queue, and set timestamps in trusted code or a reviewed trigger.

### Medium — Audit integrity and operational recovery remain unproven (still open)

- Client write privileges are withheld, which is a sound starting point, but table-level append-only intent is not tamper-proof against privileged owners.
- No trusted write API/RPC, backup/restore procedure, MFA enforcement, monitoring or incident owner exists yet.
- Free-tier recovery limitations have not been validated against business requirements.

**Required fix:** Implement server-side writes with atomic audit insertion; restrict service credentials; define retention and recovery objectives; run synthetic-data restore drills; and obtain explicit approval for any paid dependency if ₹0 cannot meet requirements.

## Required remediation order

1. Remove Auditor from direct enquiry and note table access; design a redacted view with explicit field allowlist.
2. Scope/redact audit-event access and constrain metadata.
3. Review SECURITY DEFINER ownership, default EXECUTE grants, schema privileges and RLS behavior.
4. Make disabled-account read policies consistent.
5. Keep analyst role denied until explicitly defined.
6. Finalize status transitions, null-team intake behavior and timestamp handling.
7. Add SQL migration-level tests and execute only in an explicitly approved disposable project with synthetic data.
8. Complete negative authorization, concurrency, atomicity, idempotency, rate-limit and restore tests before any real data.

## Approval and safety boundary

This review creates no cloud account, database, credential, billing arrangement or deployment. Do not execute the draft SQL or connect the browser preview. The ₹0-only rule remains in force. External provisioning, any spending, merging and production deployment each require separate explicit Founder approval.

## Acceptance checklist for the next review

- [ ] Auditor cannot select raw `enquiries` or `enquiry_notes`.
- [ ] Auditor sees only approved redacted audit/report fields and authorized team scope.
- [ ] No unintended PUBLIC EXECUTE on privileged helper functions.
- [ ] Disabled users cannot read protected profile, membership, enquiry or audit data.
- [ ] Analyst remains denied unless a narrow policy is approved and tested.
- [ ] Status enum and transition table agree exactly.
- [ ] Null-team and intake queue rules are explicit.
- [ ] Synthetic role matrix and cross-team negative tests pass.
- [ ] Backup restore and incident response are evidenced.


## Follow-up source review — 2026-12-24

The earlier critical Auditor finding above is **partially remediated in the current SQL draft** (`supabase/poc_schema_design.sql`): the current `private.can_access_enquiry()` allows only founder, in-team operations, and assigned in-team enquiry agents; the direct enquiry and internal-note policies use that helper. The draft explicitly states that `auditor` and `read_only_analyst` receive no direct access to enquiries, notes, memberships, or audit events. This is a source-level design correction only; it is not a migration execution or runtime proof. A separate team-scoped redacted reporting projection remains unimplemented.

The prior statement that Auditor can read every raw enquiry and internal note is therefore stale for the current branch version of the SQL draft and should not be treated as a current source finding. Keep the broader auditor-related gates open until tests verify raw table denial and any future redacted view's field allowlist/team scope.

### Remaining source/design blockers

1. **RLS helper recursion remains unresolved in the application SQL draft.** Its SECURITY DEFINER helpers still query `public.profiles` and `public.team_members`; the isolated authorization-projection candidate test is a separate proposed pattern and has not been integrated into the application schema or given a trusted transactional synchronization mechanism.
2. **Function owner/effective privilege model remains unproven.** The SQL draft does not provision or assign all helpers to a reviewed least-privilege owner. Synthetic owner checks do not establish migration ownership or complete effective ACLs in a target environment.
3. **PostgREST configuration remains unverified for any real target.** Keep `private` excluded from exposed schemas and verify all helper RPC denial paths against the actual intended configuration before API connection.
4. **Audit-event policy is founder-only in the current SQL draft.** Any future auditor reporting must use a dedicated redacted, team-scoped projection; do not grant direct access to raw metadata.
5. **Trigger ownership and execution context still need review.** `public.set_enquiry_updated_at()` has client EXECUTE revoked, but owner, migration role, and trigger behavior must be checked in the full disposable schema.

### New evidence and limits

The synthetic RLS projection candidate and owner/PostgREST CI fixtures passed for candidate commit `9d75b6ea53a019e54e0104e2df0fbb591bd048d5` (runs `51628984443`, `51628991467`, `51628991516`, and `51628991598`). These tests do not run the full current application SQL draft, prove source-to-projection synchronization, or verify a live Supabase/PostgREST environment. No production approval is implied.

**Updated decision:** The raw Auditor direct-access issue is corrected in the current draft source, but backend provisioning, API connection, production migration, merge, and deployment remain blocked pending the remaining security findings, full-schema synthetic tests, independent review, and separate Founder approval.
