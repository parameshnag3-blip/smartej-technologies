# Enquiry Management Security Test Specification

**Status:** Test plan only; no backend or security controls are implemented by this document.
**Test data:** Synthetic records and fake contact values only.
**Budget boundary:** ₹0 documentation/prototype work. No paid testing service or vendor is approved.

## 1. Objectives
Verify confidentiality, integrity, availability and privacy of the future Enquiry Management service. Prioritize negative authorization tests: a request must be denied even when a user manipulates URLs, IDs, request bodies, role claims or browser controls.

## 2. Test prerequisites
- Run only against an explicitly approved isolated test environment, never production.
- Use synthetic users for anonymous, agent, team lead, administrator, auditor and deactivated-user cases.
- Create at least two teams and enquiries owned by different teams/users.
- Record build/version, test identity, expected result, actual result and evidence without personal data or secrets.
- Do not run destructive, load or penetration tests against live services without separate written approval and scope.

## 3. Authentication and session tests
| ID | Test | Expected result |
|---|---|---|
| AUTH-01 | Call protected endpoint without a session | 401; no data returned |
| AUTH-02 | Use expired or revoked session | 401; session cannot be refreshed without valid re-authentication |
| AUTH-03 | Modify client-side role label or local storage | No privilege change |
| AUTH-04 | Submit forged role/team/user claims | Claims ignored or rejected; server derives authority from trusted identity |
| AUTH-05 | Attempt session fixation/reuse after logout | Old session rejected |
| AUTH-06 | Repeated failed authentication | Rate limit/monitoring behavior follows approved policy; no account enumeration |

## 4. Authorization and record-scope tests
| ID | Test | Expected result |
|---|---|---|
| ACL-01 | Agent reads own assigned enquiry | Allowed for permitted fields |
| ACL-02 | Agent reads another agent's out-of-scope enquiry | Denied; no existence disclosure |
| ACL-03 | Agent changes enquiry team/assignee in request body | Denied unless explicit permission and scope permit |
| ACL-04 | Team lead assigns to user outside their team | Denied and audited |
| ACL-05 | Auditor attempts to edit status, message or note | Denied |
| ACL-06 | User requests another team's list by changing query parameter | Out-of-scope records absent |
| ACL-07 | User requests full contact value without permission | Denied or masked |
| ACL-08 | Deactivated user uses an old session | Denied |
| ACL-09 | Unknown role, missing scope or malformed grant | Default deny |
| ACL-10 | Export endpoint requested by unauthorized user | Denied; no file generated |

## 5. Input validation and injection tests
- Reject missing required fields, unknown fields, invalid enum values and oversized input.
- Normalize whitespace and validate contact method/value on the server.
- Submit HTML/script-like text, SQL metacharacters, template syntax and Unicode edge cases; store/render as safe text and never execute.
- Verify parameterized queries/ORM binding; no query behavior may be altered by input.
- Reject invalid IDs, malformed JSON, unsupported content types and unexpected nested structures.
- Verify error messages do not expose stack traces, SQL, secrets, internal paths or customer data.

## 6. Workflow, integrity and concurrency
- Attempt every allowed and disallowed status transition for each actor role.
- Attempt direct status field edits that bypass transition endpoint; server must reject.
- Submit two concurrent updates with the same version; one succeeds and the stale request receives a conflict.
- Race two assignments; final state is consistent and both attempts are auditable.
- Retry create/assign with the same idempotency key; no duplicate side effect.
- Verify status, history and audit event commit atomically; simulated failure must not leave partial state.
- Verify closed/reopened operations require the approved role and reason.

## 7. Privacy and information leakage
- Confirm list/search responses mask restricted contact data.
- Confirm internal notes are never included in submitter-facing responses.
- Search logs, traces, analytics and error events for message/contact content, tokens and secrets; none should appear unnecessarily.
- Verify retention job deletes/anonymizes eligible data and preserves only legally required records.
- Verify access/correction/deletion request handling and backup deletion process against approved policy.
- Confirm production collection is blocked until privacy notice, purpose and retention are approved.

## 8. Abuse resistance and reliability
- Verify public submission and search endpoints have configured rate limits and abuse monitoring.
- Verify pagination has a strict maximum page size and stable ordering.
- Test malformed or repeated requests without excessive resource consumption.
- Verify unauthorized export attempts are logged and alert thresholds are defined.
- Test backup restoration, service restart, database connection loss and recovery behavior in an isolated environment.
- No file attachments in initial release; if introduced later, require a separate malware/storage/access test suite.

## 9. Audit and monitoring
- Verify successful and denied sensitive actions produce server-side audit events.
- Verify events identify actor, action, target, timestamp, outcome and request/correlation ID.
- Verify audit data cannot be changed through normal application APIs or ordinary user database credentials.
- Verify audit records omit full message/contact contents and secrets.
- Verify alerting for unusual denied access, mass listing and export attempts.

## 10. Release gates
Release is blocked by any unresolved critical/high security finding, any cross-team/record access, any sensitive data leakage, missing server-side authorization, missing tested backup/restore, missing approved retention/privacy policy, or unreviewed recurring costs/vendor terms.

Required evidence before production: completed test report; negative authorization matrix with pass results; independent security review; privacy/data inventory approval; backup/restore evidence; incident-response owner; monitoring/alert validation; explicit Founder approval of vendor, data location and costs.

## 11. Test execution record template
| Field | Value |
|---|---|
| Test run ID | To be assigned |
| Environment/build | To be recorded |
| Tester/date | To be recorded |
| Test case IDs | To be recorded |
| Result | Pass / Fail / Blocked |
| Defect reference | To be recorded |
| Evidence location | Sanitized evidence only |

**Important:** This document defines future verification. It does not claim any test has been run or any security control is present in the current browser-only preview.