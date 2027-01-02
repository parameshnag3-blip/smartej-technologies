# SMARTEJ TECHNOLOGIES Admin Login & Backend — Development Foundation

This is a development-only candidate provisioned as the isolated Supabase project `SMARTEJ-DEV` (India region). The repository intentionally contains no project credentials; no service-role secret or production data is present.

## Security model
- Public sign-up is disabled. Accounts must be provisioned by a trusted administrator.
- Exactly three roles: Founder, Manager and Staff.
- PostgreSQL Row Level Security is the authorization boundary; UI role labels are not security.
- Founder controls team and permissions. Manager access is department- and permission-scoped. Staff access is limited to exact assigned resources and permissions.
- Audit events are database-generated and client read-only.
- The last active Founder cannot be removed or demoted.
- Never put a service-role/secret key in browser code, GitHub, or this repository. Browser code may use only the publishable/anon key and the signed-in user's session.

## Local development
1. Install Docker and Supabase CLI.
2. Run `supabase start`.
3. Run `supabase test db` to apply migrations and execute pgTAP tests in the disposable local stack.
4. Copy `v2/admin-config.example.js` to `v2/admin-config.js` and set the local Supabase URL and anon/publishable key.
5. Serve the repository locally. Use synthetic accounts/data only.

## Login page
`v2/admin-console.html` provides email/password sign-in, active membership verification, session persistence, password-reset email request and sign-out. Self-registration is disabled. It displays the authenticated role and membership ID only; operational modules are not connected yet.

## Activation gates
- The isolated `SMARTEJ-DEV` development project has been created and the admin schema, department scopes and additive foreign-key indexes have been applied.
- Keep hosted project values out of committed browser files; inject only the publishable key through an approved deployment configuration. Never expose service-role/secret keys.
- Keep sign-ups disabled and bootstrap the first Founder through a trusted database-admin session.
- Test separate Founder, Manager and Staff identities, including negative access paths.
- Complete broader CRUD, session expiry, password reset, MFA, Android/mobile and desktop end-to-end tests.
- No hosted project, costs, production deployment or real customer/financial data without separate explicit approval.

## Known limitations
Hosted development database is active. The feature branch login remains deliberately disabled because project values are not committed; deployment-time configuration and secure Founder bootstrap are still required. No user has been provisioned. MFA, finance/billing tables and operational dashboard data integration are not included. The existing Admin preview remains a separate browser-localStorage demo. This is not a production release.
