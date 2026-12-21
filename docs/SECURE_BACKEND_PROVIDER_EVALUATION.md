# Secure Backend Provider Evaluation

**Status:** Architecture evaluation only — no provider has been connected and no customer data should be entered.

**Prepared:** 2026-12-21  
**Scope:** SMARTEJ TECHNOLOGIES website administration, enquiry management, product catalogue, support/content workflows, and future Business Suite services.

## Executive recommendation

Use **Supabase (PostgreSQL, Auth, Storage) as the leading candidate for the first secure admin backend**, subject to a proof-of-concept and security review. Keep **Firebase as a credible alternative**, especially if the product roadmap becomes strongly mobile/realtime-first.

This is a provisional architecture decision, not a production approval or a claim of legal compliance. Do not create a paid project or enter real personal/customer data until the founder approves the cost and the security acceptance checks below pass.

## Provider comparison

| Area | Supabase | Firebase |
|---|---|---|
| Data model | Managed PostgreSQL; relational tables, constraints, joins and SQL suit enquiries, products, roles, tickets, audit events and business records. | Cloud Firestore is a document database; flexible for app-centric data, but relational reporting and cross-record consistency need more deliberate modelling. |
| India region | Specific AWS region Mumbai: `ap-south-1`. Supabase says the selected region hosts the primary Postgres database, Auth and Storage. | Firestore offers Mumbai `asia-south1` and Delhi `asia-south2`; choose the database location at creation. |
| Free starting point | $0 tier currently includes 500 MB database, 50,000 monthly active users, 1 GB file storage and 5 GB egress. Free projects can pause after one week inactive. | Spark plan has no-cost usage quotas. Firestore free quota currently includes 1 GiB stored data, 50,000 document reads/day, 20,000 writes/day and 20,000 deletes/day. |
| Paid baseline | Pro starts at $25/month, includes daily database backups retained for 7 days and 8 GB disk; usage/compute can add cost. | Blaze is pay-as-you-go after no-cost quotas; exact cost depends on reads, writes, storage, transfer and other Google Cloud services. |
| Access control | PostgreSQL Row Level Security (RLS), SQL grants, Supabase Auth and database-side policies. Every exposed table still needs correctly configured grants, policies and tests. | Firebase Authentication plus Firestore Security Rules; rules must be designed and tested for every collection and operation. |
| Backup | Automatic daily database backups are not included in Free; Pro includes 7-day daily backups. Storage objects need a separate backup plan. | Firestore backup/restore and point-in-time recovery are billed features; export/backup configuration must be planned and costed. |
| Operational fit | Strong fit for structured admin workflows, role-based data access, financial/business records and audit reporting. | Strong fit for mobile SDKs, realtime app features, push notifications and flexible document data. |

## Why Supabase is the current front-runner

1. SMARTEJ's planned admin data is naturally relational: users and roles, enquiries, products, support tickets, content revisions and audit events.
2. PostgreSQL gives us transactions, foreign keys, unique constraints and SQL reporting for consistent business records.
3. Database-side RLS can enforce row-level access independently of the user interface.
4. A specific Mumbai region is available for the primary database, Auth and Storage.
5. We can begin with a non-production proof-of-concept on the free tier, while accepting that it pauses after inactivity and does not provide automatic backups.

## Important India data-location and compliance caution

Selecting Mumbai is a data-location control, **not proof of compliance** with India's Digital Personal Data Protection Act or any other legal requirement. Supabase's data-residency FAQ says some limited processing categories may occur outside the selected region. Firebase regional Firestore placement also does not by itself establish that every associated service or processing operation remains in India.

Before real customer data is collected, document the data flows, subprocessors, retention/deletion, user notices/consent where required, breach handling, access logging, backup location and applicable legal obligations. Obtain qualified legal/security review for the actual use case.

## Proposed first architecture (not yet deployed)

- **Frontend:** Existing GitHub Pages website remains public and contains no secrets.
- **Admin authentication:** Supabase Auth, with MFA required for privileged accounts where supported.
- **Database:** Supabase PostgreSQL in Mumbai (`ap-south-1`), if the proof-of-concept confirms the required service-region behaviour and terms.
- **Authorization:** Server/database-enforced roles and least-privilege grants; RLS on every exposed table. Founder/Super Admin, Operations Admin, Product Manager, Content Manager, Support Agent and Read-only Analyst roles.
- **Sensitive actions:** Server-side functions/API only; never place service-role/secret keys in browser JavaScript or the public GitHub repository.
- **Audit:** Append-only audit events for sign-in/security events and privileged create/update/delete/publish actions; restrict who can read them.
- **Backups:** Pro daily backups plus independent encrypted exports and a tested restore procedure before production.
- **Environments:** Separate development/staging and production projects; migrations committed to Git; no real personal data in development.
- **Initial release scope:** Admin sign-in, enquiry management and product catalogue only. Add support/content modules after the security foundation is proven.

## Proof-of-concept acceptance checklist

- [ ] Confirm exact Mumbai region for database, Auth, Storage and any functions used.
- [ ] Confirm current terms, DPA, subprocessors, data transfers and retention settings.
- [ ] Create separate development and staging environments; production remains uncreated.
- [ ] Implement MFA for privileged users and secure account recovery.
- [ ] Enable RLS on every exposed table; explicitly revoke unnecessary grants.
- [ ] Test allow/deny cases for anonymous users, each admin role, cross-tenant access and privilege escalation.
- [ ] Keep all secret/service-role keys server-side in managed secrets.
- [ ] Add rate limits, input validation, CSRF/XSS protections and secure session handling.
- [ ] Log privileged actions without logging passwords, tokens or unnecessary personal data.
- [ ] Configure encrypted backups, export and restore; demonstrate a successful restore.
- [ ] Review monthly cost alerts and spending limits before any paid activation.
- [ ] Complete independent security review before production/customer data.

## Official references

- Supabase regions: https://supabase.com/regions
- Supabase region and data residency guide: https://supabase.com/docs/guides/platform/regions
- Supabase pricing: https://supabase.com/pricing
- Supabase database backups: https://supabase.com/docs/guides/platform/backups
- Supabase Row Level Security: https://supabase.com/docs/guides/database/postgres/row-level-security
- Firebase Firestore locations: https://firebase.google.com/docs/firestore/locations
- Firebase pricing plans: https://firebase.google.com/docs/projects/billing/firebase-pricing-plans
- Firestore quotas and free tier: https://firebase.google.com/docs/firestore/quotas

---
**Decision gate:** This document recommends a candidate for a controlled proof-of-concept only. No backend is live, no admin login exists, and no production-readiness claim is made.
