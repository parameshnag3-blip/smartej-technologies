# Enquiry Workflow Security Test Cases (Draft)

**Status:** Test specification only. No backend exists and none of these tests have been run. Use synthetic records only.

## Test fixtures
Create two synthetic teams (Team A and Team B), users for each role in each team, one disabled user, and enquiries owned by each team. Use synthetic contact fields to verify redaction.

## Positive authorization tests
1. Founder can read/manage enquiries in explicitly authorized teams.
2. Operations Admin can assign an enquiry to an active member of the same authorized team.
3. Assigned Enquiry Agent can perform an approved status transition.
4. Assigned Enquiry Agent can add a bounded note to an assigned enquiry.
5. Auditor and read_only_analyst receive no direct table access in this draft. No reporting projection is enabled yet.
6. Public intake handler creates an enquiry with a server-selected, non-null intake team, initial status, and audit event.

## Negative authorization tests
1. Unauthenticated visitor cannot read protected enquiries or invoke staff operations.
2. Disabled account cannot access protected records, including through stale sessions after revocation is enforced.
3. Enquiry Agent cannot assign records or change another agent's assignment.
4. Enquiry Agent cannot access an unassigned enquiry unless explicit team policy permits it.
5. Team A user cannot read or mutate Team B records without explicit cross-team permission.
6. Auditor and read_only_analyst cannot read raw enquiries, contact details, message body, notes, memberships or audit events, and cannot invoke workflow writes.
7. Client-supplied actor ID, role, team ID, or owner ID is ignored/rejected; server session is authoritative.
8. Direct client INSERT/UPDATE/DELETE against protected tables is denied.
9. Invalid or unlisted status transition is rejected with no database change.
10. Enquiry Agent cannot reopen Resolved; privileged reopening without a reason is rejected.
11. Assignment to disabled, nonexistent, or non-member user is rejected.
12. Oversized, malformed, or unexpected fields are rejected; injection/script payloads are safely handled.
13. Error responses do not reveal whether a foreign-team record exists.
14. Enquiry creation without a server-selected team is rejected; no row with a NULL team_id can be inserted.
15. Profile and membership reads are denied to disabled profiles; inactive memberships are not returned through the self-membership path.
16. Every enquiry update advances updated_at server-side; clients cannot set or preserve an arbitrary timestamp.

## Atomicity, concurrency, and abuse tests
1. Force audit insert failure; enquiry status/version update rolls back.
2. Force enquiry update failure; no audit event is committed.
3. Submit concurrent writes with the same expected version; exactly one succeeds and the other receives 409.
4. Retry same idempotency key and payload; no duplicate state change, note, or audit event occurs.
5. Reuse an idempotency key with a different payload; request is rejected.
6. Exceed configured rate; API returns 429 without creating records.
7. Replay stale session after account disablement; access is denied under the revocation/expiry design.
8. Application roles cannot update or delete audit events.
9. Verify backup restore using synthetic data and document recovery point/time.
10. Logs and audit metadata contain no secrets or unnecessary personal data.

## Release acceptance gate
All positive and negative tests pass; atomicity, concurrency, idempotency, rate limiting, redaction, and recovery tests pass; MFA, least-privilege credentials, monitoring, retention, and incident ownership are documented; reviewer signs off before production data is permitted.

**Important:** This specification is not evidence of security until executed against the implemented backend and independently reviewed. Auditor/Analyst remain fully denied until a separately reviewed redacted reporting projection exists.
