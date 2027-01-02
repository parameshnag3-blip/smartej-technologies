# Admin Login, Permissions and Security — Implementation Plan

## Status

Planning document only. The current Admin Dashboard is a static preview and is **not an authenticated or production administration system**. This document does not add login, store credentials, connect a database, or change deployment.

## Non-negotiable security decisions

1. **No frontend-only authentication.** A password check in HTML/JavaScript, hidden routes, localStorage flags, or client-side role checks must never be treated as security.
2. **Server-side authorization.** Every protected API operation must authenticate the session and enforce permissions on the server. Deny by default.
3. **Least privilege.** Start with narrowly scoped roles:
   - Founder: manage organization settings, users, roles, and all business data.
   - Manager: manage approved operational modules and users only where explicitly permitted.
   - Staff: access only assigned modules and permitted actions.
4. **No shared accounts.** Each person has an individual account. Deactivation must revoke active sessions.
5. **No secrets in the repository or browser.** Passwords, API keys, session secrets, database credentials, and recovery codes must never be committed or embedded in client code.

## Required login controls

- Use a maintained authentication provider or a server-side authentication implementation; choose only after reviewing cost, data location, exportability, and operational requirements.
- Store passwords only as strong salted password hashes using a current password-hashing algorithm; never store plaintext or reversible passwords.
- Use secure, HttpOnly, SameSite cookies over HTTPS; rotate session identifiers after login and privilege changes.
- Add login rate limits, progressive delay, generic error messages, secure password reset, and session expiry/revocation.
- Require multi-factor authentication for Founder and Manager accounts before production launch.
- Protect state-changing requests against CSRF and validate all inputs server-side.
- Do not expose whether a particular email address has an account during login or password reset.

## Permission model

- Define permissions as explicit actions on named resources (for example, `customers.read`, `customers.write`, `users.manage`, `reports.export`).
- Check permissions on every server request, not only when rendering navigation.
- Enforce tenant/organization boundaries in the data layer so one business cannot access another business's records.
- Log role and permission changes, account creation/deactivation, login failures, and sensitive exports.
- Require confirmation and an audit entry for destructive or bulk actions.

## User management requirements

- Founder alone can invite users with a one-time, expiring invitation and assign one of the three approved roles.
- Manager may request access for a team member but cannot issue access-granting invitations, assign roles, or change permissions.
- Founder assigns any Manager operational scope; Manager coordinates Staff tasks only within the Founder-approved scope.
- Staff access is limited to explicitly assigned tasks and approved modules.
- Support suspend, reactivate, and revoke-all-sessions actions.
- Prevent removal or demotion of the last active Founder.
- Show account status and last sign-in without revealing secrets.
- Never allow a user to grant themselves higher permissions.

## Data and operational safeguards

- Validate and authorize all inputs on the server.
- Use parameterized database queries and least-privilege database credentials.
- Encrypt traffic in transit; protect backups and define a tested restore procedure.
- Keep audit logs access-controlled and tamper-resistant; avoid logging passwords, tokens, or unnecessary personal data.
- Define retention, deletion, incident response, and backup policies before accepting real customer data.
- Keep dependencies updated and run automated security checks on changes.

## Delivery stages

1. **Requirements and threat model:** confirm roles, modules, data foundership, account recovery, and audit needs.
2. **Backend selection:** compare a free-tier-capable option with clear limits and confirm whether it can meet security and data-residency needs. No paid plan or vendor commitment without approval.
3. **Authentication foundation:** implement server-side identity, secure sessions, recovery, MFA, and rate limiting.
4. **Authorization:** implement deny-by-default RBAC and organization-level data isolation; test every API route.
5. **User management and audit:** add invitations, role assignment, suspension, session revocation, and audit events.
6. **Verification:** test unauthenticated access, privilege escalation, cross-organization access, CSRF, brute-force controls, session expiry, recovery, and mobile usability.
7. **Release gate:** use synthetic data first. Production data, paid services, deployment, and release require separate approval.

## Current release blockers

- No production authentication backend or identity provider is configured.
- No verified server-side permission enforcement exists.
- No secure user-management or audit service exists.
- Browser/Android visual and security testing remain required.

**Conclusion:** Keep the current dashboard clearly labelled as a demo. Do not collect real passwords or customer information until the backend controls above are implemented and independently tested.



## Fixed access roles and permission boundaries

There are exactly three access roles. No Owner, Admin, Viewer, or fourth role may be introduced.

| Capability | Founder | Manager | Staff |
|---|---|---|---|
| Organization-wide settings | Full control | No | No |
| Invite users and assign/revoke roles | Full control | No | No |
| Grant/revoke module permissions | Full control | No | No |
| View team directory | Full control | Only with Founder-granted team-read scope | No, unless required for assigned work |
| Products/catalogue | Full control | Assigned department scope only | Assigned tasks only |
| Enquiries and support | Full control | Assigned department scope only | Assigned tickets/tasks only |
| Content and publishing | Full control | Explicitly granted content permissions only | Assigned tasks; publish only if explicitly granted |
| Finance, billing and financial reports | Full control | Only with explicit Founder-granted scope | No |
| Audit log and sensitive exports | Full control | Only with explicit Founder-granted scope | No |
| Cross-organization access | Never | Never | Never |

**Enforcement rules:** Founder alone has team.manage authority. Manager and Staff can never grant themselves or others roles or permissions. Manager permissions are limited to Founder-approved departments and actions. Staff permissions are limited to assigned tasks. Deny by default; enforce every check on the server/database, not only in the UI. A user must never access another organization. Retain at least one active Founder.

**Current backend draft and validation status:** a follow-up Supabase migration now drafts department scopes for Managers/Staff, resource department ownership, exact Staff task assignments, Manager shared-department team visibility, and last-active-Founder protection. The test suite includes 76 structural pgTAP assertions plus 30 synthetic authenticated Founder/Manager/Staff scope assertions. A local Supabase CI workflow has been added on the backend feature branch. These controls remain unmerged. The backend feature PR #117 has now passed 106/106 pgTAP assertions in an isolated local Supabase CI run (76 structural checks + 30 synthetic authenticated Founder/Manager/Staff scope checks). This is not production validation; additional review and any further changes require another passing CI run. Existing rows with no department assignment remain Founder-only.
