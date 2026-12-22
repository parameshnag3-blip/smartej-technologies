#!/usr/bin/env bash
set -euo pipefail

: "${PGHOST:=127.0.0.1}"
: "${PGPORT:=5432}"
: "${PGUSER:=postgres}"
: "${PGPASSWORD:=postgres}"
: "${PGDATABASE:=postgres}"
export PGHOST PGPORT PGUSER PGPASSWORD PGDATABASE

psql -v ON_ERROR_STOP=1 <<'SQL'
create role anon nologin;
create role authenticated nologin;
create schema auth;
create table auth.users (id uuid primary key);
create or replace function auth.uid()
returns uuid
language sql
stable
as $$
  select nullif(current_setting('request.jwt.claim.sub', true), '')::uuid
$$;
grant usage on schema auth to authenticated;
grant execute on function auth.uid() to authenticated;
SQL

psql -v ON_ERROR_STOP=1 -f supabase/poc_schema_design.sql

# Compile the separate trusted-write draft in the same disposable PostgreSQL instance.
psql -v ON_ERROR_STOP=1 -f supabase/enquiry_write_functions_draft.sql

psql -v ON_ERROR_STOP=1 <<'SQL'
do $$
declare
  table_name text;
begin
  foreach table_name in array array[
    'teams', 'profiles', 'team_members', 'enquiries',
    'enquiry_notes', 'audit_events'
  ] loop
    if not (
      select c.relrowsecurity
      from pg_class c
      join pg_namespace n on n.oid = c.relnamespace
      where n.nspname = 'public' and c.relname = table_name
    ) then
      raise exception 'RLS is not enabled for public.%', table_name;
    end if;
  end loop;

  if has_schema_privilege('anon', 'private', 'USAGE')
     or has_schema_privilege('anon', 'private', 'CREATE')
     or has_schema_privilege('authenticated', 'private', 'CREATE') then
    raise exception 'Unexpected client privilege on private schema';
  end if;

  if not has_schema_privilege('authenticated', 'private', 'USAGE') then
    raise exception 'authenticated requires private schema USAGE for policy evaluation';
  end if;

  if has_function_privilege('anon', 'private.is_active_admin()', 'EXECUTE') then
    raise exception 'anon must not execute private helper functions';
  end if;

  if not has_function_privilege('authenticated', 'private.is_active_admin()', 'EXECUTE') then
    raise exception 'authenticated must execute the RLS helper';
  end if;

  if has_function_privilege('authenticated', 'public.set_enquiry_updated_at()', 'EXECUTE') then
    raise exception 'authenticated must not execute trigger function directly';
  end if;
end
$$;

select 'PostgreSQL schema execution and privilege smoke checks passed.' as result;
SQL


# Seed fictional identities and records, then exercise the actual RLS policies
# under the authenticated database role. All fixtures are disposable CI data.
psql -v ON_ERROR_STOP=1 <<'SQL'
insert into auth.users (id) values
  ('00000000-0000-4000-8000-000000000001'),
  ('00000000-0000-4000-8000-000000000002'),
  ('00000000-0000-4000-8000-000000000003'),
  ('00000000-0000-4000-8000-000000000004'),
  ('00000000-0000-4000-8000-000000000005'),
  ('00000000-0000-4000-8000-000000000006'),
  ('00000000-0000-4000-8000-000000000007'),
  ('00000000-0000-4000-8000-000000000008'),
  ('00000000-0000-4000-8000-000000000009');

insert into public.profiles (user_id, display_name, role, active) values
  ('00000000-0000-4000-8000-000000000001', 'CI Founder', 'founder_admin', true),
  ('00000000-0000-4000-8000-000000000002', 'CI Red Ops', 'operations_admin', true),
  ('00000000-0000-4000-8000-000000000003', 'CI Red Agent 1', 'enquiry_agent', true),
  ('00000000-0000-4000-8000-000000000004', 'CI Red Agent 2', 'enquiry_agent', true),
  ('00000000-0000-4000-8000-000000000005', 'CI Blue Ops', 'operations_admin', true),
  ('00000000-0000-4000-8000-000000000006', 'CI Analyst', 'read_only_analyst', true),
  ('00000000-0000-4000-8000-000000000007', 'CI Auditor', 'auditor', true),
  ('00000000-0000-4000-8000-000000000008', 'CI Inactive', 'enquiry_agent', false),
  ('00000000-0000-4000-8000-000000000009', 'CI No Team', 'enquiry_agent', true);

insert into public.teams (id, name) values
  ('10000000-0000-4000-8000-000000000001', 'CI Team Red'),
  ('10000000-0000-4000-8000-000000000002', 'CI Team Blue');

insert into public.team_members (team_id, user_id) values
  ('10000000-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000001'),
  ('10000000-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000002'),
  ('10000000-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000003'),
  ('10000000-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000004'),
  ('10000000-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000006'),
  ('10000000-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000007'),
  ('10000000-0000-4000-8000-000000000001', '00000000-0000-4000-8000-000000000008'),
  ('10000000-0000-4000-8000-000000000002', '00000000-0000-4000-8000-000000000005');

insert into public.enquiries
  (id, team_id, assigned_to, category, subject, message, status, resolution_reason)
values
  ('20000000-0000-4000-8000-000000000001',
   '10000000-0000-4000-8000-000000000001',
   '00000000-0000-4000-8000-000000000003',
   'general', 'CI Red 1', 'Synthetic CI fixture', 'new', null),
  ('20000000-0000-4000-8000-000000000002',
   '10000000-0000-4000-8000-000000000001',
   '00000000-0000-4000-8000-000000000004',
   'general', 'CI Red 2', 'Synthetic CI fixture', 'in_progress', null),
  ('20000000-0000-4000-8000-000000000003',
   '10000000-0000-4000-8000-000000000002',
   '00000000-0000-4000-8000-000000000005',
   'general', 'CI Blue 1', 'Synthetic CI fixture', 'open', null);

insert into public.enquiry_notes (enquiry_id, author_user_id, note) values
  ('20000000-0000-4000-8000-000000000001',
   '00000000-0000-4000-8000-000000000003', 'Synthetic red note'),
  ('20000000-0000-4000-8000-000000000002',
   '00000000-0000-4000-8000-000000000004', 'Synthetic red note'),
  ('20000000-0000-4000-8000-000000000003',
   '00000000-0000-4000-8000-000000000005', 'Synthetic blue note');

insert into public.audit_events (actor_user_id, event_type, entity_type, entity_id)
values ('00000000-0000-4000-8000-000000000001',
        'ci_fixture', 'enquiry', '20000000-0000-4000-8000-000000000001');
SQL

# Exercise note creation, status transition, scope denial, and stale-version rejection.
psql -v ON_ERROR_STOP=1 <<'SQL'
begin;
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000003', true);
do $$
declare
  note_id uuid;
  next_version integer;
  audit_actor uuid;
begin
  note_id := private.add_enquiry_note(
    '20000000-0000-4000-8000-000000000001',
    'Synthetic CI note added by assigned agent'
  );
  if note_id is null then raise exception 'Note function returned no ID'; end if;

  next_version := private.transition_enquiry_status(
    '20000000-0000-4000-8000-000000000001',
    'open',
    null,
    1
  );
  if next_version <> 2 then raise exception 'Expected version 2, got %', next_version; end if;

  select actor_user_id into audit_actor
  from public.audit_events
  where entity_id = '20000000-0000-4000-8000-000000000001'
    and event_type = 'enquiry.status_changed'
  order by id desc limit 1;
  if audit_actor <> auth.uid() then
    raise exception 'Audit actor was not derived from authenticated identity';
  end if;

  begin
    perform private.transition_enquiry_status(
      '20000000-0000-4000-8000-000000000001',
      'in_progress',
      null,
      1
    );
    raise exception 'Expected stale_version rejection';
  exception when sqlstate '40001' then
    null;
  end;

  begin
    perform private.add_enquiry_note(
      '20000000-0000-4000-8000-000000000002',
      'Agent 1 must not note Agent 2 enquiry'
    );
    raise exception 'Expected out-of-scope rejection';
  exception when sqlstate 'P0002' then
    null;
  end;
end
$$;
commit;
SQL

psql -v ON_ERROR_STOP=1 <<'SQL'
begin;
set local role authenticated;
do $$
declare
  visible_count integer;
  actor uuid;
begin
  -- Founder: all teams, enquiries, notes and raw audit events.
  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000001', true);
  select count(*) into visible_count from public.enquiries;
  if visible_count <> 3 then raise exception 'Founder expected 3 enquiries, got %', visible_count; end if;
  select count(*) into visible_count from public.teams;
  if visible_count <> 2 then raise exception 'Founder expected 2 teams, got %', visible_count; end if;
  select count(*) into visible_count from public.audit_events;
  if visible_count <> 3 then raise exception 'Founder expected 3 audit events after write tests, got %', visible_count; end if;

  -- Red operations admin: both red enquiries, no blue data.
  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000002', true);
  select count(*) into visible_count from public.enquiries;
  if visible_count <> 2 then raise exception 'Red ops expected 2 enquiries, got %', visible_count; end if;
  select count(*) into visible_count from public.teams;
  if visible_count <> 1 then raise exception 'Red ops expected 1 team, got %', visible_count; end if;
  select count(*) into visible_count from public.audit_events;
  if visible_count <> 0 then raise exception 'Red ops must not read audit events'; end if;

  -- Agent 1: own assigned enquiry only; cannot see another agent's record.
  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000003', true);
  select count(*) into visible_count from public.enquiries;
  if visible_count <> 1 then raise exception 'Agent 1 expected 1 enquiry, got %', visible_count; end if;
  if not exists (select 1 from public.enquiries where id = '20000000-0000-4000-8000-000000000001')
     or exists (select 1 from public.enquiries where id = '20000000-0000-4000-8000-000000000002') then
    raise exception 'Agent 1 assignment boundary failed';
  end if;
  select count(*) into visible_count from public.enquiry_notes;
  if visible_count <> 2 then raise exception 'Agent 1 expected 2 notes after write test, got %', visible_count; end if;

  -- Agent 2: separate assignment boundary.
  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000004', true);
  select count(*) into visible_count from public.enquiries;
  if visible_count <> 1 then raise exception 'Agent 2 expected 1 enquiry, got %', visible_count; end if;
  if exists (select 1 from public.enquiries where id = '20000000-0000-4000-8000-000000000001') then
    raise exception 'Agent 2 can see Agent 1 enquiry';
  end if;

  -- Blue operations admin: blue only.
  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000005', true);
  select count(*) into visible_count from public.enquiries;
  if visible_count <> 1 or not exists (
    select 1 from public.enquiries where id = '20000000-0000-4000-8000-000000000003'
  ) then raise exception 'Blue ops team isolation failed'; end if;

  -- Analyst and auditor have no direct raw-table access through RLS.
  foreach actor in array array[
    '00000000-0000-4000-8000-000000000006'::uuid,
    '00000000-0000-4000-8000-000000000007'::uuid,
    '00000000-0000-4000-8000-000000000008'::uuid,
    '00000000-0000-4000-8000-000000000009'::uuid
  ] loop
    perform set_config('request.jwt.claim.sub', actor::text, true);
    select count(*) into visible_count from public.enquiries;
    if visible_count <> 0 then raise exception 'Restricted actor % can read enquiries', actor; end if;
    select count(*) into visible_count from public.enquiry_notes;
    if visible_count <> 0 then raise exception 'Restricted actor % can read notes', actor; end if;
    select count(*) into visible_count from public.audit_events;
    if visible_count <> 0 then raise exception 'Restricted actor % can read audit events', actor; end if;
  end loop;

  -- Client roles must not have direct write privileges.
  if has_table_privilege('authenticated', 'public.enquiries', 'INSERT')
     or has_table_privilege('authenticated', 'public.enquiries', 'UPDATE')
     or has_table_privilege('authenticated', 'public.enquiries', 'DELETE')
     or has_table_privilege('authenticated', 'public.profiles', 'UPDATE') then
    raise exception 'Authenticated unexpectedly has direct write privileges';
  end if;
end
$$;
commit;

select 'PostgreSQL RLS integration checks passed for founder, operations, agents, analyst, auditor, inactive and unassigned users.' as result;
SQL

# Negative authorization and transition tests. These run only against disposable CI fixtures.
psql -v ON_ERROR_STOP=1 <<'SQL'
insert into public.enquiries
  (id, team_id, assigned_to, category, subject, message, status, resolution_reason)
values
  ('20000000-0000-4000-8000-000000000004',
   '10000000-0000-4000-8000-000000000001',
   '00000000-0000-4000-8000-000000000003',
   'general', 'CI Resolved', 'Synthetic CI fixture', 'resolved', 'Fixture resolution');
SQL

psql -v ON_ERROR_STOP=1 <<'SQL'
begin;
set local role authenticated;
do $$
begin
  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000003', true);
  begin
    perform private.transition_enquiry_status(
      '20000000-0000-4000-8000-000000000001', 'resolved', '   ', 2
    );
    raise exception 'Expected resolution reason validation rejection';
  exception when sqlstate '22023' then
    if sqlerrm <> 'invalid_transition' then raise; end if;
  end;

  begin
    perform private.transition_enquiry_status(
      '20000000-0000-4000-8000-000000000004', 'open', 'Agent cannot reopen', 1
    );
    raise exception 'Expected agent reopen rejection';
  exception when sqlstate '22023' then
    if sqlerrm <> 'invalid_transition' then raise; end if;
  end;

  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000008', true);
  begin
    perform private.add_enquiry_note(
      '20000000-0000-4000-8000-000000000001', 'Inactive actor must be denied'
    );
    raise exception 'Expected inactive actor rejection';
  exception when sqlstate '42501' then
    if sqlerrm <> 'forbidden' then raise; end if;
  end;

  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000006', true);
  begin
    perform private.add_enquiry_note(
      '20000000-0000-4000-8000-000000000001', 'Analyst must be denied'
    );
    raise exception 'Expected analyst scope rejection';
  exception when sqlstate 'P0002' then
    if sqlerrm <> 'not_found_or_out_of_scope' then raise; end if;
  end;
end
$$;
rollback;
SQL

# Missing verified identity must be rejected before any mutation.
psql -v ON_ERROR_STOP=1 <<'SQL'
begin;
set local role authenticated;
select set_config('request.jwt.claim.sub', '', true);
do $$
begin
  begin
    perform private.add_enquiry_note(
      '20000000-0000-4000-8000-000000000001',
      'Unauthenticated caller must be denied'
    );
    raise exception 'Expected authentication_required rejection';
  exception when sqlstate '28000' then
    if sqlerrm <> 'authentication_required' then raise; end if;
  end;
end
$$;
rollback;
SQL

# Force audit insertion to fail; the enquiry update must roll back atomically.
psql -v ON_ERROR_STOP=1 <<'SQL'
create or replace function public.ci_reject_reopen_audit()
returns trigger language plpgsql as $$
begin
  if new.event_type = 'enquiry.reopened' then
    raise exception using errcode = 'P0001', message = 'ci_forced_audit_failure';
  end if;
  return new;
end
$$;
create trigger ci_reject_reopen_audit
before insert on public.audit_events
for each row execute function public.ci_reject_reopen_audit();
SQL

psql -v ON_ERROR_STOP=1 <<'SQL'
begin;
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000001', true);
do $$
declare
  current_status public.enquiry_status;
  current_version integer;
begin
  begin
    perform private.transition_enquiry_status(
      '20000000-0000-4000-8000-000000000004',
      'open',
      'CI rollback verification',
      1
    );
    raise exception 'Expected forced audit failure';
  exception when sqlstate 'P0001' then
    if sqlerrm <> 'ci_forced_audit_failure' then raise; end if;
  end;

  select status, version into current_status, current_version
  from public.enquiries
  where id = '20000000-0000-4000-8000-000000000004';

  if current_status <> 'resolved' or current_version <> 1 then
    raise exception 'Business update was not rolled back with audit failure';
  end if;
end
$$;
rollback;
SQL

psql -v ON_ERROR_STOP=1 <<'SQL'
drop trigger ci_reject_reopen_audit on public.audit_events;
drop function public.ci_reject_reopen_audit();
select 'Enquiry negative authorization, missing identity, and audit atomicity checks passed.' as result;
SQL

# Trusted-write assignment boundary: another agent and another team must not mutate.
psql -v ON_ERROR_STOP=1 <<'SQL'
begin;
set local role authenticated;
do $$
begin
  -- Agent 2 is in Team Red but is not assigned to Red enquiry 1.
  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000004', true);
  begin
    perform private.transition_enquiry_status(
      '20000000-0000-4000-8000-000000000001', 'open', null, 1
    );
    raise exception 'Expected unassigned same-team agent denial';
  exception when sqlstate 'P0002' then
    if sqlerrm <> 'not_found_or_out_of_scope' then raise; end if;
  end;

  -- Blue operations admin must not mutate a Team Red enquiry.
  perform set_config('request.jwt.claim.sub', '00000000-0000-4000-8000-000000000005', true);
  begin
    perform private.add_enquiry_note(
      '20000000-0000-4000-8000-000000000001',
      'Cross-team note must be denied'
    );
    raise exception 'Expected cross-team operations denial';
  exception when sqlstate 'P0002' then
    if sqlerrm <> 'not_found_or_out_of_scope' then raise; end if;
  end;
end
$$;
rollback;
SQL

select 'Trusted-write assignment and cross-team denial checks passed.' as result;
