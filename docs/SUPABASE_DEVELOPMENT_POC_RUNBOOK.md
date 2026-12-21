# Supabase Development Proof-of-Concept Runbook

**Status:** Preparation checklist only. No Supabase project has been created or connected.  
**Related decisions:** `docs/SECURE_BACKEND_PROVIDER_EVALUATION.md`, `docs/ADMIN_DATA_SCHEMA_AND_AUTHORIZATION.md`.

## 1. Purpose and limits

This runbook defines a safe, low-cost development-only proof-of-concept (PoC) for the SMARTEJ admin foundation. It is not approval to launch production, collect customer data, or enable public admin registration.

The current GitHub Pages site and admin preview remain static and public. Do not add login forms that pretend to authenticate users. Do not put service-role keys, database passwords, access tokens or other secrets in the repository, HTML, JavaScript, screenshots or chat.

## 2. Before creating any project

- [ ] Founder explicitly approves creating a development project.
- [ ] Confirm the current Supabase Free plan limits and inactivity-pause behaviour.
- [ ] Confirm the project region selector offers Mumbai (`ap-south-1`) for the required services.
- [ ] Review current Supabase terms, data-processing terms, subprocessors and data-transfer details.
- [ ] Use a dedicated project email/account controlled by the company founder; enable MFA on that account.
- [ ] Set a strong unique project/database password and store it in a reputable password manager.
- [ ] Do not enter real customer, employee or personal data. Use synthetic test identities only.
- [ ] Do not add billing or upgrade to a paid plan without explicit budget approval.

If the required India region is unavailable for any required service, stop and reassess rather than silently selecting another region.

## 3. Development project configuration

When approved, configure a development project only:

1. Project name: `smartej-admin-dev`.
2. Region: Mumbai (`ap-south-1`), only after confirming availability for the services in scope.
3. Authentication: disable public sign-ups; provision test administrators through a controlled invitation/admin process.
4. Require MFA for privileged test administrators where supported.
5. Use separate development and production projects. Do not create production yet.
6. Keep database backups/export separate from the project; Free tier does not include the same automatic backup coverage as paid tiers.
7. Set usage monitoring and review project activity regularly. Free projects may pause after inactivity.
8. Do not enable optional services (Edge Functions, Storage, Realtime, email delivery) until a documented need and cost review exists.

## 4. Secret handling

- Service-role key and database password are secrets. They must never appear in browser code or Git.
- Any server-side secret must be stored only in the hosting platform's secret manager/environment configuration.
- The Supabase publishable/anon key is designed for client use, but only after every exposed table has appropriate grants and tested Row Level Security. For this PoC, prefer server-mediated access until the security tests pass.
- Add local environment files to `.gitignore`; commit only an example file containing placeholder names and no values.
- Rotate any secret that is accidentally exposed; removing it from the latest commit alone is not sufficient.

## 5. PoC scope (synthetic data only)

Build in this order:

1. Authenticated test-admin sign-in, invitation and sign-out.
2. Minimal admin profile and role catalogue.
3. Founder/Super Admin and Read-only Analyst roles first.
4. RLS enabled before inserting any application records.
5. A minimal products table with synthetic sample rows.
6. Enquiries only after privacy fields and retention policy are approved.
7. Audit events for sign-in and privileged changes.

Do not implement public self-registration, public admin endpoints, real customer imports, payment processing, or production website publishing in this PoC.

## 6. Mandatory test cases

- Anonymous requests cannot read or write admin data.
- Signed-in user with no active admin role is denied.
- Analyst cannot read direct identifiers or message bodies.
- A non-Founder cannot assign roles or change account status.
- Client-supplied role values cannot elevate privileges.
- Direct REST/API requests receive the same authorization as the UI.
- RLS is enabled on every exposed table; grants are explicitly reviewed.
- Invalid input is rejected without partial writes.
- Audit events cannot be modified by ordinary admin roles.
- Secrets are absent from repository history and frontend bundles.
- Export and restore are demonstrated using synthetic records in an isolated environment.

Keep test results and migration versions as release evidence. A green static website CI workflow does not prove database security.

## 7. Cost and stop conditions

- Stay on the Free plan for the development PoC if its current limits are sufficient.
- Do not enable billing or a paid upgrade without founder approval and a written monthly estimate.
- Stop if the required region, MFA, access controls, export/restore, or acceptable data-processing terms cannot be confirmed.
- Stop before any real personal data is added until privacy/legal and independent security review are complete.
- Delete the development project only after exporting any needed synthetic test evidence and confirming no active dependency remains.

## 8. Completion definition

The PoC is complete only when the project configuration is documented, role-based negative tests pass, backup/restore is demonstrated, no secrets are exposed, and an independent review has recorded findings. This still does not mean the system is production-ready.

**Current state:** Not started — no project, credentials, database or login has been provisioned.
