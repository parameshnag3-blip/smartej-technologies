# SMARTEJ TECHNOLOGIES — Admin Invitation and Founder Bootstrap

**Status:** Implementation contract and development checklist only. No live login, invitation email, founder account, or backend has been provisioned.
**Scope:** First secure admin identity flow for the development proof-of-concept.

## 1. Non-negotiable rules

- No public self-registration. An unauthenticated visitor cannot create an administrator account.
- Do not add a password form to the GitHub Pages site and pretend it is secure. Authentication must be handled by the managed identity provider.
- Never ask the founder to send a password, one-time code, recovery code, service-role key, database password, or private API key in chat or commit it to Git.
- The Founder/Super Admin account is created through a controlled provider-side bootstrap process, not through a public sign-up page.
- Every invite, role assignment, suspension, resend, and revocation is performed through a trusted server-side operation and produces an audit event.
- A client-supplied role, email, actor ID, or account status is never trusted as authorization evidence.

## 2. Founder account bootstrap

1. Founder creates/controls the dedicated company project account and enables MFA on that provider account.
2. After a development project is separately approved and provisioned, the founder signs in through the provider's hosted authentication flow.
3. A one-time, server-side bootstrap operation verifies the authenticated provider user ID against a configured founder identity allowlist.
4. The operation creates the minimum admin profile row and assigns only founder_super_admin.
5. Bootstrap is disabled immediately after the first successful assignment. It must not be a reusable public endpoint.
6. The founder verifies MFA, recovery options, session revocation and a successful sign-out/sign-in cycle.
7. A second founder/super-admin recovery path is documented and tested before any production use; do not rely on a shared account.

**Stop condition:** If the project cannot securely verify the founder identity without exposing a secret in browser code, do not bootstrap the account.

## 3. Admin invitation lifecycle

1. Founder enters the invitee's work email and selects one approved role.
2. Server validates the caller's active founder role, normalizes the email, checks role allowlist and prevents self-escalation.
3. Server creates a short-lived, single-use invitation using the identity provider's admin API; invite secret is delivered only by the provider's email flow.
4. Invitation record stores provider invite reference, normalized email, proposed role, inviter, creation/expiry time and status. It does not store raw invite tokens.
5. Invitee accepts through the provider-hosted flow, verifies the email and sets up MFA where available.
6. Server verifies the accepted identity matches the invitation, then creates/activates the profile and applies the pre-approved role.
7. Invitation is marked accepted and an audit event is appended.
8. Expired, revoked, duplicate and already-registered invitations fail safely. Resending invalidates the previous invitation where supported.

## 4. Role and account lifecycle

- Initial roles: founder_super_admin, operations_admin, product_manager, content_manager, support_agent, readonly_analyst.
- Only an active Founder/Super Admin may invite, assign/revoke roles, suspend or reactivate an administrator.
- The invited role is fixed at invitation time and cannot be changed by the invitee or browser request.
- No role means no admin access. Suspended accounts are denied even if their identity-provider session remains valid.
- Last active Founder/Super Admin cannot be removed or demoted through the normal workflow.
- Role changes and suspension require explicit confirmation, server-side authorization and audit logging.
- Support least-privilege role changes; never silently grant Founder permissions.

## 5. Session and account recovery requirements

- Use provider-hosted sign-in, email verification and recovery pages.
- Require MFA for Founder/Super Admin and prefer MFA for all administrators.
- Use secure provider-managed session storage; do not put tokens in localStorage or URL query strings.
- Use short-lived access sessions and provider-supported refresh-token rotation/revocation.
- Rate-limit sign-in, invite creation, resend and recovery attempts.
- Generic public error messages must not reveal whether an email address has an account.
- On suspension or role revocation, revoke sessions where supported and deny access immediately at database/API policy level.
- Never log passwords, OTPs, recovery codes, access tokens or raw invitation tokens.

## 6. Required audit events

Record, with UTC timestamp and trusted actor identity:
- founder_bootstrap_completed
- admin_invitation_created
- admin_invitation_resent
- admin_invitation_revoked
- admin_invitation_accepted
- admin_role_assigned
- admin_role_revoked
- admin_account_suspended
- admin_account_reactivated
- admin_session_revoked

Audit metadata must be minimized. Do not include credentials, tokens, message contents or unnecessary personal data. Ordinary administrators cannot update or delete audit events.

## 7. Development acceptance tests (synthetic identities only)

- Anonymous visitor cannot sign in as an admin by creating a public account.
- A non-founder cannot create, resend or revoke invitations.
- An invitee cannot change the role in the request payload or browser tools.
- Invitation is single-use, expires, and can be revoked.
- Invitation email mismatch is rejected.
- Expired/revoked invite cannot activate an admin profile.
- Suspended user and user without an active role are denied at API/database level.
- Product Manager cannot invite users, change roles or publish content.
- Analyst cannot access contact identifiers or message bodies.
- Founder cannot remove/demote the last active founder through the normal workflow.
- Audit records are written by trusted server-side code and cannot be edited by ordinary admins.
- MFA, recovery, session revocation and backup/restore procedures are tested.
- No secret appears in Git history, public JavaScript, browser storage, logs or screenshots.

## 8. Implementation boundary

This document is not a live authentication implementation. The repository remains a static GitHub Pages site. The next executable step requires separate explicit approval to create a development-only provider project after confirming the provider's current free-tier limits, Mumbai region availability, account security and terms. Do not create a production project, enable billing, send invitations, or add real user/customer data as part of this development checklist.

**Completion claim:** No founder account exists in the backend until a real provider project is provisioned and the bootstrap flow is executed and tested.
