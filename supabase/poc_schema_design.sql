-- SMARTEJ TECHNOLOGIES — Admin PoC schema (DESIGN ONLY)
-- Synthetic data only. Do not run until a separate explicit cloud-provisioning approval.
-- Review every policy in a disposable project before connecting any UI.

create extension if not exists pgcrypto;

create type public.admin_role as enum
  ('founder_admin', 'operations_admin', 'enquiry_agent', 'read_only_analyst', 'auditor');

create type public.enquiry_status as enum
  ('new', 'open', 'in_progress', 'waiting_submitter', 'resolved');

create table public.teams (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 1 and 100),
  active boolean not null default true,
  created_at timestamptz not null default now()
);

-- Provision profile/role rows only through a trusted administrative process.
-- No self-service role assignment or client-side profile writes.
create table public.profiles (
  user_id uuid primary key references auth.users(id) on delete restrict,
  display_name text not null check (char_length(display_name) between 1 and 100),
  role public.admin_role not null,
  active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.team_members (
  team_id uuid not null references public.teams(id) on delete restrict,
  user_id uuid not null references public.profiles(user_id) on delete restrict,
  active boolean not null default true,
  created_at timestamptz not null default now(),
  primary key (team_id, user_id)
);

create table public.enquiries (
  id uuid primary key default gen_random_uuid(),
  reference_code text not null unique default ('ENQ-' || upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 12))),
  team_id uuid not null references public.teams(id) on delete restrict,
  assigned_to uuid references public.profiles(user_id) on delete restrict,
  submitter_name text check (submitter_name is null or char_length(submitter_name) <= 100),
  contact_method text check (contact_method is null or contact_method in ('email', 'phone')),
  contact_value text check (contact_value is null or char_length(contact_value) <= 254),
  category text not null check (char_length(category) between 1 and 80),
  subject text not null check (char_length(subject) between 1 and 160),
  message text not null check (char_length(message) between 1 and 5000),
  status public.enquiry_status not null default 'new',
  resolution_reason text check (resolution_reason is null or char_length(resolution_reason) <= 500),
  version integer not null default 1 check (version > 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((contact_method is null and contact_value is null) or
         (contact_method is not null and contact_value is not null)),
  check (status <> 'resolved' or resolution_reason is not null)
);

create index enquiries_team_status_created_idx
  on public.enquiries(team_id, status, created_at desc);
create index enquiries_assignee_status_idx
  on public.enquiries(assigned_to, status);

-- Every enquiry belongs to a real team, including public intake. The trusted
-- intake handler must choose the designated intake team server-side. No NULL
-- team queue is permitted. Keep updated_at server-managed on every row update.
create or replace function public.set_enquiry_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;
create trigger enquiries_set_updated_at
before update on public.enquiries
for each row execute function public.set_enquiry_updated_at();

create table public.enquiry_notes (
  id uuid primary key default gen_random_uuid(),
  enquiry_id uuid not null references public.enquiries(id) on delete restrict,
  author_user_id uuid not null references public.profiles(user_id) on delete restrict,
  note text not null check (char_length(note) between 1 and 3000),
  created_at timestamptz not null default now()
);
create index enquiry_notes_enquiry_created_idx
  on public.enquiry_notes(enquiry_id, created_at);

-- Append-only intent. Real tamper resistance requires trusted server-side writes
-- and restrictive grants; a table alone is not an immutable audit system.
create table public.audit_events (
  id bigint generated always as identity primary key,
  actor_user_id uuid references public.profiles(user_id) on delete restrict,
  event_type text not null check (char_length(event_type) between 1 and 80),
  entity_type text not null check (char_length(entity_type) between 1 and 80),
  entity_id uuid,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index audit_events_created_idx on public.audit_events(created_at desc);

-- Private policy-helper schema: keep it OUTSIDE Supabase/PostgREST exposed schemas.
-- Authenticated needs schema USAGE/EXECUTE for RLS evaluation, but API clients
-- must not be able to address these helpers through public RPC endpoints.
create schema if not exists private;
-- Explicitly remove both CREATE and USAGE from client roles first; then grant
-- only USAGE to authenticated so RLS can resolve policy helpers.
revoke all on schema private from public, anon, authenticated;
grant usage on schema private to authenticated;

-- Security helper functions. Fixed search_path limits object-shadowing risk.
create or replace function private.current_admin_role()
returns public.admin_role
language sql
stable
security definer
set search_path = ''
as $$
  select p.role
  from public.profiles p
  where p.user_id = (select auth.uid())
    and p.active = true
$$;

create or replace function private.is_active_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.user_id = (select auth.uid()) and p.active = true
  )
$$;

create or replace function private.is_founder_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles p
    where p.user_id = (select auth.uid())
      and p.active = true
      and p.role = 'founder_admin'
  )
$$;

create or replace function private.is_team_member(target_team uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.team_members tm
    join public.profiles p on p.user_id = tm.user_id
    where tm.team_id = target_team
      and tm.user_id = (select auth.uid())
      and tm.active = true
      and p.active = true
  )
$$;

create or replace function private.can_access_enquiry(target_team uuid, target_assignee uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    private.is_founder_admin()
    or (
      private.current_admin_role() = 'operations_admin'
      and private.is_team_member(target_team)
    )
    or (
      private.current_admin_role() = 'enquiry_agent'
      and target_assignee = (select auth.uid())
      and private.is_team_member(target_team)
    )
$$;

-- Restrict direct invocation of SECURITY DEFINER helpers. These functions are
-- policy helpers, not public APIs. The migration owner must be a dedicated,
-- least-privileged no-login role; review owner privileges before execution.
revoke all on function private.current_admin_role() from public, anon, authenticated;
revoke all on function private.is_active_admin() from public, anon, authenticated;
revoke all on function private.is_founder_admin() from public, anon, authenticated;
revoke all on function private.is_team_member(uuid) from public, anon, authenticated;
revoke all on function private.can_access_enquiry(uuid, uuid) from public, anon, authenticated;
grant execute on function private.current_admin_role() to authenticated;
grant execute on function private.is_active_admin() to authenticated;
grant execute on function private.is_founder_admin() to authenticated;
grant execute on function private.is_team_member(uuid) to authenticated;
grant execute on function private.can_access_enquiry(uuid, uuid) to authenticated;

-- Trigger function is not a client-facing RPC.
revoke all on function public.set_enquiry_updated_at() from public, anon, authenticated;

-- Enable RLS on every exposed table.
alter table public.teams enable row level security;
alter table public.profiles enable row level security;
alter table public.team_members enable row level security;
alter table public.enquiries enable row level security;
alter table public.enquiry_notes enable row level security;
alter table public.audit_events enable row level security;

-- Remove default client privileges; grant only the minimum needed.
revoke all on public.teams, public.profiles, public.team_members,
  public.enquiries, public.enquiry_notes, public.audit_events from anon, authenticated;

grant select on public.teams, public.profiles, public.team_members to authenticated;
grant select on public.enquiries, public.enquiry_notes, public.audit_events to authenticated;

-- No client insert/update/delete grants on profiles, teams, team_members or audit_events.
-- Enquiry and note writes intentionally remain unavailable until trusted RPC/API
-- functions with explicit transition validation and audit writes are implemented.

create policy "active users read own profile"
on public.profiles for select to authenticated
using (private.is_active_admin() and (user_id = (select auth.uid()) or private.is_founder_admin()));

create policy "active users read teams in scope"
on public.teams for select to authenticated
using (
  private.is_active_admin()
  and (private.is_founder_admin() or private.is_team_member(id))
);

create policy "users read team memberships in scope"
on public.team_members for select to authenticated
using (
  private.is_active_admin()
  and (
    (user_id = (select auth.uid()) and active = true)
    or private.is_founder_admin()
    or private.is_team_member(team_id)
  )
);

create policy "scoped enquiry read"
on public.enquiries for select to authenticated
using (private.can_access_enquiry(team_id, assigned_to));

create policy "scoped internal note read"
on public.enquiry_notes for select to authenticated
using (
  exists (
    select 1 from public.enquiries e
    where e.id = enquiry_id
      and private.can_access_enquiry(e.team_id, e.assigned_to)
  )
);

create policy "founder reads audit events"
on public.audit_events for select to authenticated
using (private.is_active_admin() and private.is_founder_admin());

-- Auditor and read_only_analyst deliberately receive no direct access to
-- enquiries, notes, memberships, or audit_events in this draft. Add a separate
-- team-scoped redacted projection only after its field allowlist and tests are
-- approved; never reuse the raw enquiry helper for reporting.

-- Explicitly no INSERT/UPDATE/DELETE policies are created for client roles.
-- Future writes must go through trusted server-side/RPC functions that:
-- 1) verify actor and team scope;
-- 2) validate status transition and assignment;
-- 3) use optimistic version checks;
-- 4) write audit_events in the same transaction;
-- 5) never allow users to set their own role or audit actor.

-- IMPORTANT REVIEW NOTES:
-- * Auditor and read_only_analyst are denied all direct table access. A separate
--   team-scoped redacted reporting projection is not yet implemented.
-- * Public intake must assign a designated team server-side; team_id is NOT NULL.
-- * 'reopened' is an event/action, not a stored status. Resolved -> open requires
--   a privileged, reasoned transition through a future trusted write API.
-- * 'closed' is intentionally excluded until retention/archive policy is approved.
-- * Founder role is powerful; require MFA and independent access review.
-- * SECURITY DEFINER ownership and privileges still need expert review in a
--   disposable project; explicit grants here are not proof of runtime safety.
-- * Do not treat this design file as a tested or production-secure migration.
