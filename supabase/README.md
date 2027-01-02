# SMARTEJ TECHNOLOGIES Admin Login & Backend — Development Foundation

This is a development-only candidate. No hosted Supabase project is connected, no credentials are committed, and no production data is present.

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
- Create/approve a dedicated development Supabase project first; do not use production.
- Apply migrations in timestamp order to a fresh development database only after review.
- Keep sign-ups disabled and bootstrap the first Founder through a trusted database-admin session.
- Test separate Founder, Manager and Staff identities, including negative access paths.
- Complete broader CRUD, session expiry, password reset, MFA, Android/mobile and desktop end-to-end tests.
- No hosted project, costs, production deployment or real customer/financial data without separate explicit approval.

## Known limitations
No hosted backend is active. The public login page reports “Backend is not configured yet” until a development project is deliberately connected. MFA, finance/billing tables and operational dashboard data integration are not included. The existing Admin preview remains a separate browser-localStorage demo. This is not a production release.
