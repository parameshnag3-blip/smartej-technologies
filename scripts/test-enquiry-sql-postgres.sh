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
SQL

psql -v ON_ERROR_STOP=1 -f supabase/poc_schema_design.sql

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
