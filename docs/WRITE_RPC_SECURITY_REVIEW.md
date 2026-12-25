# Enquiry Write RPC Security Review

**Status: review-only; not production approval.**  
**Reviewed branch:** `feature/admin-dashboard-consolidated-preview`  
**Reviewed source:** `supabase/enquiry_write_functions_draft.sql`, `supabase/poc_schema_design.sql`, and the projection-backed helper draft.

## Current draft behavior

The draft defines `private.add_enquiry_note(uuid,text)` and `private.transition_enquiry_status(uuid,public.enquiry_status,text,integer)`. Both are SECURITY DEFINER, use an empty search_path, require `auth.uid()`, check an active profile role, lock the enquiry row, call `private.can_access_enquiry`, and insert an audit event in the same transaction. Status transitions use an optimistic version check.

## Release-blocking findings

1. **No separate restricted write owner is assigned.** The functions inherit the migration executor's ownership when created. The application RLS test currently fails because SECURITY DEFINER helpers remain superuser/BYPASSRLS-owned. Do not solve this by reusing the read-only policy-helper owner: write functions need a distinct, tightly scoped owner with only the exact DML/SELECT privileges required.
2. **Actor authorization still reads `public.profiles`.** The functions select role/active directly from the source table. Replace this with a reviewed projection-backed active-user/role check, or another trusted non-recursive authorization boundary. Do not rely on a superuser owner to bypass RLS.
3. **The current helper integration is synthetic.** Passing tests cover the isolated read helper draft and fixture, not these two write RPC bodies applied to the actual application schema. A real disposable application integration suite is still required.
4. **Privilege minimization is not demonstrated.** Specify and test the write owner's exact table/column grants: enquiry row read/lock, permitted enquiry column updates, note insert, audit insert, and only required helper execution. It must not own tables, have BYPASSRLS, inherit privileged roles, or gain broad schema/table privileges.
5. **Audit integrity needs a trust-boundary test.** Confirm the caller cannot choose `actor_user_id`, mutate/delete audit rows, or invoke an untrusted path that bypasses the atomic audit insert. Verify rollback leaves neither the business mutation nor an orphan audit event.
6. **Role transition policy is underspecified.** Define which roles may add notes, move each status, resolve, and reopen. The present draft permits any active role that passes row scope to resolve an in-progress enquiry; product authorization approval is needed before locking this behavior.
7. **Concurrency and edge cases remain untested.** Add two-session stale-version races, missing/out-of-scope IDs, null status, invalid transitions, blank/oversized notes and reasons, inactive/revoked actor, reassignment during concurrent update, audit failure rollback, and duplicate/replayed requests.
8. **PostgREST exposure is an external gate.** Keep `private` excluded from exposed schemas and independently verify the deployed API configuration. A disposable negative fixture is not proof about a real deployment.

## Safe next implementation sequence

1. Approve the role-by-action matrix for note creation, resolve, reopen, and ordinary status changes.
2. Define a dedicated no-login, no-superuser, no-BYPASSRLS write-function owner, separate from both the projection read owner and provisioning writer.
3. Rewrite actor checks against the approved projection and split function privileges to the minimum required operations.
4. Add a disposable test that applies the actual schema, projection sync, read helpers, and both write RPCs together; test grants and runtime behavior as anon/authenticated roles.
5. Add concurrency, rollback/audit atomicity, role matrix, and API non-exposure tests.
6. Keep the full-application RLS owner gate failing until the real schema passes. Never weaken or skip the gate to obtain a green workflow.

**No live database was changed. No production migration, deployment, or paid service is authorized by this review.**
