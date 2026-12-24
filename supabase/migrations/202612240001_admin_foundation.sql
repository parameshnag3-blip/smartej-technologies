-- SMARTEJ TECHNOLOGIES admin foundation (development PoC only)
-- Apply only to a fresh Supabase DEVELOPMENT project after founder approval.
-- No customer data. Do not expose service_role credentials in browser code.

begin;

create table if not exists public.admin_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '',
  account_status text not null default 'pending'
    check (account_status in ('pending', 'active', 'suspended')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.admin_roles (
  id smallint generated always as identity primary key,
  role_key text not null unique
    check (role_key in ('founder_super_admin', 'operations_admin',
      'product_manager', 'content_manager', 'support_agent', 'readonly_analyst')),
  description text not null default ''
);

create table if not exists public.admin_user_roles (
  user_id uuid not null references auth.users(id) on delete cascade,
  role_id smallint not null references public.admin_roles(id) on delete restrict,
  assigned_by uuid references auth.users(id) on delete set null,
  assigned_at timestamptz not null default now(),
  primary key (user_id, role_id)
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique
    check (slug = lower(slug) and slug ~ '^[a-z0-9]+([a-z0-9-]*[a-z0-9])?$'),
  name text not null check (length(trim(name)) between 1 and 160),
  description text not null default '',
  category text not null default '',
  visibility text not null default 'private'
    check (visibility in ('private', 'public')),
  release_state text not null default 'draft'
    check (release_state in ('draft', 'review', 'approved', 'archived')),
  created_by uuid references auth.users(id) on delete set null,
  updated_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.audit_events (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users(id) on delete set null,
  action text not null check (length(trim(action)) between 1 and 100),
  target_type text not null default '',
  target_id text not null default '',
  safe_metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

insert into public.admin_roles (role_key, description) values
 ('founder_super_admin', 'Founder; full privileged administration'),
 ('operations_admin', 'Scoped operational administration'),
 ('product_manager', 'Manage product catalogue'),
 ('content_manager', 'Manage content drafts and revisions'),
 ('support_agent', 'Assigned support work only'),
 ('readonly_analyst', 'Approved aggregate reporting only')
on conflict (role_key) do nothing;

create index if not exists admin_user_roles_user_idx
  on public.admin_user_roles(user_id);
create index if not exists products_release_state_idx
  on public.products(release_state);
create index if not exists audit_events_created_at_idx
  on public.audit_events(created_at desc);

-- The function reads role membership from trusted database rows, never JWT/user input.
create or replace function public.has_admin_role(required_role text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.admin_user_roles ur
    join public.admin_roles r on r.id = ur.role_id
    join public.admin_profiles p on p.user_id = ur.user_id
    where ur.user_id = (select auth.uid())
      and p.account_status = 'active'
      and r.role_key = required_role
  );
$$;

revoke all on function public.has_admin_role(text) from public;
grant execute on function public.has_admin_role(text) to authenticated;

alter table public.admin_profiles enable row level security;
alter table public.admin_roles enable row level security;
alter table public.admin_user_roles enable row level security;
alter table public.products enable row level security;
alter table public.audit_events enable row level security;

-- Explicit least-privilege grants. RLS policies below further restrict rows.
revoke all on public.admin_profiles, public.admin_roles, public.admin_user_roles,
  public.products, public.audit_events from anon, authenticated;
grant select on public.admin_profiles, public.admin_roles, public.admin_user_roles
  to authenticated;
grant select, insert, update, delete on public.products to authenticated;
-- No sequence grants for clients; audit writes are server-only.
-- No client grants on audit_events: trusted server-side code only.

create policy admin_profiles_read_self_or_founder
on public.admin_profiles for select to authenticated
using (user_id = (select auth.uid()) or public.has_admin_role('founder_super_admin'));

create policy admin_roles_read_authenticated
on public.admin_roles for select to authenticated
using (auth.uid() is not null);

create policy admin_user_roles_read_self_or_founder
on public.admin_user_roles for select to authenticated
using (user_id = (select auth.uid()) or public.has_admin_role('founder_super_admin'));

create policy products_read_authorized_admins
on public.products for select to authenticated
using (
  public.has_admin_role('founder_super_admin')
  or public.has_admin_role('product_manager')
);

create policy products_insert_authorized_admins
on public.products for insert to authenticated
with check (
  (public.has_admin_role('founder_super_admin')
   or public.has_admin_role('product_manager'))
  and (created_by is null or created_by = (select auth.uid()))
  and (updated_by is null or updated_by = (select auth.uid()))
  and (
    public.has_admin_role('founder_super_admin')
    or (visibility = 'private' and release_state in ('draft', 'review'))
  )
);

create policy products_update_authorized_admins
on public.products for update to authenticated
using (
  public.has_admin_role('founder_super_admin')
  or public.has_admin_role('product_manager')
)
with check (
  (public.has_admin_role('founder_super_admin')
   or public.has_admin_role('product_manager'))
  and (created_by is null or created_by = (select auth.uid()))
  and (updated_by is null or updated_by = (select auth.uid()))
  and (
    public.has_admin_role('founder_super_admin')
    or (visibility = 'private' and release_state in ('draft', 'review'))
  )
);

create policy products_delete_founder_only
on public.products for delete to authenticated
using (public.has_admin_role('founder_super_admin'));

-- Intentionally no client policies/grants for audit_events and no client writes
-- to profiles or role assignments. Provision/assign admins through trusted
-- owner-controlled server/database operations after verifying identity.

commit;
