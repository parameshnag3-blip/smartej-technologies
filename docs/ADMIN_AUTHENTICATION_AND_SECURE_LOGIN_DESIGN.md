# SMARTEJ TECHNOLOGIES — Admin Authentication & Secure Login Design

**Status:** Design proposal only — not implemented, not connected to a Supabase project, and not approved for production.

## 1. Security objectives

- Admin access is invitation-only; there is no public admin registration.
- Authentication proves identity; database authorization separately decides what that identity may do.
- Deny access by default, including for authenticated users without an active admin profile and role.
- Never trust a role, user ID, account status, or permission supplied by browser JavaScript.
- Never put a Supabase service-role key, database password, or other secret in the website repository or browser bundle.
- Keep development, staging, and production environments separate.

## 2. Proposed sign-in experience

1. An authorized Founder creates/invites an administrator through a trusted server-side administrative workflow.
2. The invited person verifies their email and signs in using Supabase Auth email OTP/magic link. Password sign-in may be enabled only if the security review chooses it and password-reset controls are defined.
3. The server verifies the Auth session and checks that an active admin profile and at least one approved role assignment exist.
4. The user is routed only to the modules permitted by their server/database role.
5. Sign-out clears the local session; sensitive actions require a fresh valid session and server-side authorization.

Email OTP is a proposed first POC method, not a guarantee against mailbox compromise. Admin email accounts should use strong unique credentials and MFA at the email provider.

## 3. MFA and session policy

- Require MFA for Founder/Super Admin and all privileged administrators before granting administrative access.
- Prefer TOTP MFA for the initial controlled POC; evaluate recovery codes and lost-device procedures before launch.
- Enforce MFA assurance level on the server for privileged operations. Hiding buttons in the UI is not enforcement.
- Define idle timeout, absolute session lifetime, refresh-token revocation, and re-authentication for sensitive actions before production.
- Revoke sessions promptly when an account is suspended, role is removed, or compromise is suspected.
- Do not implement custom token storage or hand-written authentication cryptography.

## 4. Roles and least privilege

| Role | Intended scope |
|---|---|
| Founder / Super Admin | Full administration, invite/revoke admin access, security settings |
| Operations Admin | Approved operational queues and workflows |
| Product Manager | Product catalogue create/update; deletion requires Founder |
| Content Manager | Website content drafts and publishing workflow, once implemented |
| Support Agent | Assigned support tickets only, once implemented |
| Read-only Analyst | Approved aggregate reports only, once implemented |

The current draft migration does not yet implement all these scopes. In particular, product read policies are currently broader than the final least-privilege design; they must be narrowed before any real data is used. Content, support, enquiries, and analytics tables/policies are not yet implemented.

## 5. Authorization enforcement

- Use Supabase Auth only for identity/session verification.
- Enforce permissions with PostgreSQL RLS and trusted server-side checks.
- Keep role assignments non-writable from the browser. Only a protected Founder workflow may assign or revoke roles.
- A user's own profile must not allow them to change account status, roles, or identity fields.
- For each mutation, validate the requested operation, record ownership/scope, allowed fields, and current account status on the server.
- Use deny-by-default policies and explicit grants. Test both allowed and denied access for every role.
- Treat any SECURITY DEFINER function as privileged code: fixed search path, fully qualified names, narrow grants, reviewed owner, and tests for RLS bypass behavior.

## 6. Account lifecycle

- Invite only; do not auto-promote the first account to Founder.
- Bootstrap the first Founder through a documented, out-of-band, one-time trusted operator procedure after verifying identity.
- Suspend accounts immediately on suspected compromise or offboarding; revoke sessions and remove role assignments as part of the same controlled process.
- Role changes and invitations must generate server-side audit events.
- Account recovery must verify identity independently; support staff must never ask users to disclose OTPs or recovery codes.

## 7. Audit, privacy, and abuse controls

- Log sign-in success/failure, invitations, role changes, suspensions, sensitive reads where appropriate, exports, and privileged mutations.
- Do not log passwords, OTPs, access/refresh tokens, secrets, or unnecessary personal data.
- Make audit records append-only for application roles; restrict reading to approved roles.
- Add rate limits and abuse monitoring at the authentication and server/API layers.
- Define retention, backup encryption, incident response, and data-subject request procedures before real personal data is stored.

## 8. Required implementation sequence

1. Create a disposable Supabase development project only after explicit account/project approval and region/cost review.
2. Apply reviewed schema to that disposable project, never production.
3. Configure Auth email provider, invite-only access, redirect allow-list, MFA, session settings, and rate limits.
4. Implement a server-side invite/bootstrap workflow with no public self-registration.
5. Implement login/logout/recovery UI; UI is not the authorization boundary.
6. Test anonymous, authenticated-no-role, suspended, and each role against every table and endpoint.
7. Verify that browser/network inspection reveals no service-role key or database secret.
8. Complete independent security/privacy review before any production data or public launch.

## 9. Acceptance tests

- Anonymous visitors cannot read or mutate admin data.
- Authenticated users without an active profile/role are denied.
- Suspended users are denied even with an otherwise valid session.
- A Product Manager cannot assign roles, read audit events, or delete products.
- A Support Agent cannot read unassigned tickets (once support module exists).
- A Read-only Analyst cannot mutate any record.
- A user cannot promote themselves, change their account status, or spoof actor IDs.
- A revoked role/session loses access promptly.
- Sensitive actions fail if required MFA assurance is absent.
- No secret appears in frontend source, static assets, repository history, or browser network responses.

## 10. Current limitations and decision gates

- GitHub Pages is a static hosting platform; it cannot securely host admin secrets or provide server-side authorization by itself.
- The current admin dashboard remains a visual preview with sample data.
- The SQL migration in PR #42 is a draft and has not been executed or security-certified.
- No Supabase project, live login, email delivery, MFA, or production database has been configured.
- Do not connect customer data or use this design to claim production readiness.
- Before selecting a provider or region, verify current pricing, data processing/subprocessors, backup behavior, and applicable Indian privacy/legal requirements.

**Decision:** Proceed only with a synthetic-data development proof of concept after explicit project approval. No paid provisioning or production activation is authorized by this document.
