-- SMARTEJ TECHNOLOGIES — initial admin foundation (DRAFT ONLY)
-- NOT APPROVED FOR EXECUTION. Review with a Supabase test project first.
-- No customer/enquiry/support data is included in this initial foundation.
-- Target: Supabase PostgreSQL. Requires Supabase Auth schema/functions.
--
-- Security notes:
-- * All application tables are in public and have RLS enabled.
-- * No public/anon access is granted.
-- * Role assignment and profile provisioning are intentionally service-side only.
-- * Never expose a service_role key in browser code.
-- * Review grants and policies in the actual project before using real data.

begin;

create table if not exists public.admin_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null check (char_length(display_name) between 1 and 100),
  account_status text not null default 'active'
    check (account_status in ('active', 'suspended')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.admin_roles (
  id smallint generated always as identity primary key,
  role_key text not null unique
    check (role_key in (
      'founder_super_admin',
      'operations_admin',
      'product_manager',
      'content_manager',
      'support_agent',
      'readonly_analyst'
    )),
  description text not null
);

create table if not exists public.admin_user_roles (
  user_id uuid not null references public.admin_profiles(user_id) on delete cascade,
  role_id smallint not null references public.admin_roles(id) on delete restrict,
  assigned_by uuid references auth.users(id) on delete set null,
  assigned_at timestamptz not null default now(),
  primary key (user_id, role_id)
);

create table if not exists public.products (
  id uuid primary key default gen_random_uuid(),
  slug text not null unique
    check (slug ~ '^[a-z0-9]+([a-z0-9-]*[a-z0-9])?$'),
  name text not null check (char_length(name) between 1 and 160),
  description text not null default '',
  category text not null default 'general',
  visibility text not null default 'private'
    check (visibility in ('private', 'public')),
  release_state text not null default 'draft'
    check (release_state in ('draft', 'review', 'approved', 'published', 'archived')),
  created_by uuid references auth.users(id) on delete set null,
  updated_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- Keep product attribution and timestamps server-derived, not client-supplied.
create or replace function public.set_product_audit_columns()
returns trigger
language plpgsql
set search_path = ''
as $
begin
  if tg_op = 'INSERT' then
    new.created_by := auth.uid();
    new.created_at := now();
  end if;
  new.updated_by := auth.uid();
  new.updated_at := now();
  return new;
end;
$;

revoke all on function public.set_product_audit_columns() from public, anon, authenticated;

create trigger products_set_audit_columns
before insert or update on public.products
for each row execute function public.set_product_audit_columns();

create table if not exists public.audit_events (
  id bigint generated always as identity primary key,
  actor_id uuid references auth.users(id) on delete set null,
  action text not null check (char_length(action) between 1 and 100),
  target_type text not null check (char_length(target_type) between 1 and 80),
  target_id text,
  safe_metadata jsonb not null default '{}'::jsonb
    check (jsonb_typeof(safe_metadata) = 'object')
    check (pg_column_size(safe_metadata) <= 8192),
  created_at timestamptz not null default now()
);

insert into public.admin_roles (role_key, description) values
  ('founder_super_admin', 'Full administration and security ownership'),
  ('operations_admin', 'Operational workflows with scoped access'),
  ('product_manager', 'Product catalogue management'),
  ('content_manager', 'Website content workflow management'),
  ('support_agent', 'Assigned support work only'),
  ('readonly_analyst', 'Approved aggregate reporting only')
on conflict (role_key) do nothing;

-- Helper function reads role membership without exposing the mapping table.
-- Fixed search_path and fully qualified object names are deliberate.
create or replace function public.has_active_admin_role(required_role text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.admin_profiles p
    join public.admin_user_roles ur on ur.user_id = p.user_id
    join public.admin_roles r on r.id = ur.role_id
    where p.user_id = auth.uid()
      and p.account_status = 'active'
      and r.role_key = required_role
  );
$$;

revoke all on function public.has_active_admin_role(text) from public, anon;
grant execute on function public.has_active_admin_role(text) to authenticated;

alter table public.admin_profiles enable row level security;
alter table public.admin_roles enable row level security;
alter table public.admin_user_roles enable row level security;
alter table public.products enable row level security;
alter table public.audit_events enable row level security;

-- Explicit table grants. RLS remains the row-level gate.
revoke all on public.admin_profiles, public.admin_roles,
  public.admin_user_roles, public.products, public.audit_events
from public, anon, authenticated;

grant select on public.admin_profiles, public.admin_roles,
  public.admin_user_roles, public.products, public.audit_events
to authenticated;

grant insert, update, delete on public.products to authenticated;

-- Profiles: users see only their own profile; Founder can see all.
create policy "profile_self_or_founder_read"
on public.admin_profiles for select to authenticated
using (
  user_id = auth.uid()
  or public.has_active_admin_role('founder_super_admin')
);

-- Roles: active admins may read role labels, never mutate them through client API.
create policy "active_admin_read_roles"
on public.admin_roles for select to authenticated
using (
  public.has_active_admin_role('founder_super_admin')
  or public.has_active_admin_role('operations_admin')
  or public.has_active_admin_role('product_manager')
  or public.has_active_admin_role('content_manager')
  or public.has_active_admin_role('support_agent')
  or public.has_active_admin_role('readonly_analyst')
);

-- Role assignments: only Founder may read; no client-side write policies.
create policy "founder_read_role_assignments"
on public.admin_user_roles for select to authenticated
using (public.has_active_admin_role('founder_super_admin'));

-- Products: active admin roles may read. Writes restricted to Founder/Product Manager.
create policy "active_admin_read_products"
on public.products for select to authenticated
using (
  public.has_active_admin_role('founder_super_admin')
  or public.has_active_admin_role('product_manager')
  or public.has_active_admin_role('operations_admin')
  or public.has_active_admin_role('content_manager')
  or public.has_active_admin_role('support_agent')
  or public.has_active_admin_role('readonly_analyst')
);

create policy "product_manager_insert_products"
on public.products for insert to authenticated
with check (
  public.has_active_admin_role('founder_super_admin')
  or public.has_active_admin_role('product_manager')
);

create policy "product_manager_update_products"
on public.products for update to authenticated
using (
  public.has_active_admin_role('founder_super_admin')
  or public.has_active_admin_role('product_manager')
)
with check (
  public.has_active_admin_role('founder_super_admin')
  or public.has_active_admin_role('product_manager')
);

create policy "founder_delete_products"
on public.products for delete to authenticated
using (public.has_active_admin_role('founder_super_admin'));

-- Audit log: Founder can read. No authenticated insert/update/delete policy.
-- Trusted server-side code may write events with a server-only credential.
create policy "founder_read_audit_events"
on public.audit_events for select to authenticated
using (public.has_active_admin_role('founder_super_admin'));

commit;

-- REQUIRED BEFORE ANY EXECUTION:
-- 1. Review the exact Supabase project version, grants, default privileges and extensions.
-- 2. Confirm role bootstrap process; never make first user Founder automatically.
-- 3. Test anonymous, no-role and each-role allow/deny paths in a disposable project.
-- 4. Review SECURITY DEFINER function ownership and bypass-RLS implications.
-- 5. Add column-level restrictions / trusted server-side validation for audit metadata.
-- 6. Review backup, retention, privacy and region requirements.
-- 7. This draft does not implement enquiries, content, support, public product publishing,
--    MFA enforcement, rate limits, session lifecycle, or a complete audit writer.
