# Supabase Free — Development Proof-of-Concept Setup Checklist

**Date:** 2026-12-21  
**Project:** SMARTEJ TECHNOLOGIES — Admin Dashboard & Enquiry Management  
**Budget ceiling:** ₹0. No paid upgrade, billing activation, payment method, or paid add-on is authorized.  
**Status:** Preparation only. No Supabase account/project has been created.

## 1. Purpose and boundary

This checklist prepares a development-only proof-of-concept (PoC) for synthetic test data. It is not a production deployment plan. Do not enter real customer, employee, financial, identity, or confidential information.

## 2. Before creating a cloud project

- [ ] Founder explicitly confirms creation of a Supabase Free development project.
- [ ] Confirm no payment method is required or added.
- [ ] Confirm project name and region before creation.
- [ ] Confirm Free-tier quotas, inactivity/pause behavior, backup/restore limits and current terms from official Supabase documentation.
- [ ] If any step requests payment details, paid upgrade, or a charge, stop and ask the Founder.

## 3. Minimum data model for synthetic PoC

Proposed entities only:
- `profiles`: user identity reference and role mapping.
- `teams`: organizational grouping.
- `team_members`: profile-to-team membership.
- `enquiries`: synthetic enquiry records with status, owner and timestamps.
- `enquiry_notes`: internal synthetic notes.
- `audit_events`: append-oriented event records for PoC evaluation.

Use generated fake names, fake contact details and clearly fictional content. Never copy live records.

## 4. Security baseline — required before connecting any UI

- Enable Row Level Security (RLS) on every exposed table.
- Start with deny-by-default policies; grant only explicitly tested actions.
- Keep service-role and secret keys out of browser code, Git, screenshots and public logs.
- Use authenticated sessions; never treat a hidden UI button or client-side role label as authorization.
- Enforce team/record scope in database policies or trusted server-side code.
- Validate input on the trusted side; limit query results and pagination.
- Use least-privilege access for every role.
- Do not expose audit-event mutation to ordinary users.
- Do not enable public table access for convenience.
- Store no passwords or OTP secrets in application tables.

## 5. Role test matrix

Test only with synthetic accounts:
- Founder/Admin: allowed administrative actions, with privileged actions separately verified.
- Manager: permitted team-scoped enquiry actions only.
- Staff: permitted assigned/owned enquiry actions only.
- Read-only reviewer: read-only access to explicitly allowed records.
- Unauthenticated visitor: no access to protected records.

For each role, test both allowed and denied actions, including attempts to read or modify another team's records.

## 6. Backup and recovery gate

The Free tier may not provide automatic daily database backups. Therefore:
- Do not store production data in this PoC.
- Document a manual export/restore rehearsal using synthetic data only.
- Record what is and is not recoverable (database, uploaded files, auth users, secrets and configuration).
- Do not claim recovery readiness until a restore has been demonstrated.
- If reliable automated backups are mandatory, remain in prototype mode until a no-cost compliant solution is verified or the Founder separately approves a budget.

## 7. Acceptance checks before any UI connection

- [ ] RLS enabled on every exposed table.
- [ ] Negative authorization tests pass for every role.
- [ ] Cross-team data isolation verified.
- [ ] Secret keys absent from client bundle and repository.
- [ ] Public/anonymous access explicitly tested and denied where not intended.
- [ ] Synthetic data only.
- [ ] Backup/restore limitations documented and recovery test completed.
- [ ] No paid feature or billing activation used.
- [ ] Founder reviews the evidence before proceeding.

## 8. Stop conditions

Stop immediately if:
- A payment method, paid plan or charge is requested.
- Required security controls are unavailable on the Free tier.
- Backup/recovery needs cannot be met safely at ₹0.
- Real data would be needed to test a feature.
- Any authorization test unexpectedly exposes another user's or team's data.

## 9. Official references to re-check at setup time

- Supabase pricing: https://supabase.com/pricing
- Supabase database security / RLS: https://supabase.com/docs/guides/database/postgres/row-level-security
- Supabase API keys: https://supabase.com/docs/guides/api/api-keys
- Supabase backups: https://supabase.com/docs/guides/platform/backups
- Supabase regions: https://supabase.com/docs/guides/platform/regions

Terms and quotas can change. Re-check official documentation at the time of setup.

## 10. Current decision

Founder has approved a ₹0-only technology direction. This checklist is preparation, not permission to create an external account or project. Obtain a separate explicit confirmation before cloud provisioning.
