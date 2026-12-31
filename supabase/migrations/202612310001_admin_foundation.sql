-- SMARTEJ TECHNOLOGIES Admin Console: secure database foundation
-- Apply only to a dedicated Supabase development project after review.
-- No production data, users, credentials, or project provisioning are included.

-- Prevent future public-schema objects from receiving accidental API grants.
-- This migration is expected to run under the postgres migration founder.
alter default privileges for role postgres in schema public
  revoke all on tables from anon, authenticated;
alter default privileges for role postgres in schema public
  revoke all on sequences from anon, authenticated;
alter default privileges for role postgres in schema public
  revoke execute on functions from public;

create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to authenticated;

create table public.organizations (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(trim(name)) between 2 and 120),
  slug text not null unique check (slug ~ '^[a-z0-9][a-z0-9-]{1,58}[a-z0-9]$'),
  created_at timestamptz not null default now()
);

create table public.admin_profiles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default '' check (char_length(display_name) <= 80),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.org_memberships (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null check (role in ('founder','manager','staff')),
  status text not null default 'active' check (status in ('active','suspended')),
  created_at timestamptz not null default now(),
  unique (org_id, user_id),
  unique (id, org_id)
);
create index org_memberships_user_org_idx on public.org_memberships(user_id, org_id);

create table public.org_permissions (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  membership_id uuid not null,
  permission text not null check (permission in (
    'team.read','team.manage','products.read','products.write',
    'enquiries.read','enquiries.write','support.read','support.write',
    'content.read','content.write','content.publish',
    'reports.read','reports.export','audit.read'
  )),
  created_at timestamptz not null default now(),
  unique (membership_id, permission),
  foreign key (membership_id, org_id)
    references public.org_memberships(id, org_id) on delete cascade
);
create index org_permissions_membership_permission_idx on public.org_permissions(membership_id, permission);

create table public.products (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 1 and 120),
  description text not null default '' check (char_length(description) <= 5000),
  category text not null default 'Other' check (char_length(category) <= 60),
  visibility text not null default 'draft' check (visibility in ('draft','public')),
  release_stage text not null default 'planned' check (release_stage in ('planned','prototype','early_build','beta','live')),
  created_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create index products_org_updated_idx on public.products(org_id, updated_at desc);

create table public.enquiries (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  reference_code text not null,
  summary text not null check (char_length(trim(summary)) between 1 and 160),
  source text not null default 'website' check (source in ('website','referral','social','other')),
  priority text not null default 'normal' check (priority in ('low','normal','high')),
  status text not null default 'new' check (status in ('new','in_review','responded','closed')),
  assigned_to uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, reference_code)
);
create index enquiries_org_status_created_idx on public.enquiries(org_id, status, created_at desc);

create table public.support_tickets (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  reference_code text not null,
  requester_alias text not null default 'Requester' check (char_length(requester_alias) <= 80),
  summary text not null check (char_length(trim(summary)) between 1 and 160),
  category text not null default 'other' check (category in ('product','technical','account','other')),
  priority text not null default 'normal' check (priority in ('low','normal','high')),
  status text not null default 'new' check (status in ('new','in_progress','waiting','resolved')),
  assigned_to uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, reference_code)
);
create index support_org_status_created_idx on public.support_tickets(org_id, status, created_at desc);

create table public.content_pages (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  slug text not null check (slug ~ '^[a-z0-9][a-z0-9/-]{0,118}$'),
  language_code text not null check (language_code in ('en','or','hi','bn','ta','te','mr','gu')),
  title text not null check (char_length(trim(title)) between 1 and 160),
  body text not null default '' check (char_length(body) <= 50000),
  stage text not null default 'draft' check (stage in ('draft','review','approved','published')),
  revision integer not null default 1 check (revision > 0),
  created_by uuid references auth.users(id) on delete set null,
  updated_by uuid references auth.users(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique (org_id, slug, language_code)
);
create index content_org_stage_idx on public.content_pages(org_id, stage, updated_at desc);

create table public.audit_events (
  id bigint generated always as identity primary key,
  org_id uuid not null references public.organizations(id) on delete cascade,
  actor_user_id uuid references auth.users(id) on delete set null,
  action text not null check (char_length(action) <= 40),
  resource_type text not null check (char_length(resource_type) <= 40),
  resource_id text,
  created_at timestamptz not null default now()
);
create index audit_org_created_idx on public.audit_events(org_id, created_at desc);

-- Keep the profile record in sync with Auth without exposing Auth secrets.
create or replace function private.create_admin_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.admin_profiles(user_id, display_name)
  values (new.id, coalesce(new.raw_user_meta_data ->> 'display_name', ''))
  on conflict (user_id) do nothing;
  return new;
end;
$$;
revoke all on function private.create_admin_profile() from public, anon, authenticated;
create trigger on_auth_user_created_admin_profile
  after insert on auth.users
  for each row execute function private.create_admin_profile();

create or replace function private.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;
revoke all on function private.touch_updated_at() from public, anon, authenticated;

create trigger products_touch_updated_at before update on public.products
for each row execute function private.touch_updated_at();
create trigger enquiries_touch_updated_at before update on public.enquiries
for each row execute function private.touch_updated_at();
create trigger support_touch_updated_at before update on public.support_tickets
for each row execute function private.touch_updated_at();
create trigger content_touch_updated_at before update on public.content_pages
for each row execute function private.touch_updated_at();
create trigger profiles_touch_updated_at before update on public.admin_profiles
for each row execute function private.touch_updated_at();

-- These helpers are not exposed through the Data API schema.
create or replace function private.has_org_permission(target_org uuid, required_permission text)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.org_memberships m
    where m.org_id = target_org
      and m.user_id = (select auth.uid())
      and m.status = 'active'
      and (
        m.role = 'founder'
        or (
          required_permission <> 'team.manage'
          and exists (
            select 1
            from public.org_permissions p
            where p.membership_id = m.id
              and p.permission = required_permission
          )
        )
      )
  );
$$;
revoke all on function private.has_org_permission(uuid, text) from public, anon;
grant execute on function private.has_org_permission(uuid, text) to authenticated;

create or replace function private.is_org_member(target_org uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.org_memberships m
    where m.org_id = target_org
      and m.user_id = (select auth.uid())
      and m.status = 'active'
  );
$$;
revoke all on function private.is_org_member(uuid) from public, anon;
grant execute on function private.is_org_member(uuid) to authenticated;

-- Protect the final active Founder from accidental removal or demotion.
create or replace function private.protect_last_active_founder()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  remaining_founders integer;
begin
  if old.role = 'founder' and old.status = 'active' then
    if tg_op = 'DELETE' or new.role <> 'founder' or new.status <> 'active' then
      select count(*) into remaining_founders
      from public.org_memberships m
      where m.org_id = old.org_id
        and m.role = 'founder'
        and m.status = 'active'
        and m.id <> old.id;
      if remaining_founders = 0 then
        raise exception 'An organization must retain at least one active Founder';
      end if;
    end if;
  end if;
  if tg_op = 'DELETE' then return old; end if;
  return new;
end;
$$;
revoke all on function private.protect_last_active_founder() from public, anon, authenticated;
create trigger protect_last_active_founder
before update or delete on public.org_memberships
for each row execute function private.protect_last_active_founder();

-- Audit records are created by database triggers; clients cannot insert or edit them.
create or replace function private.write_admin_audit_event()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  row_data jsonb;
  audit_org_id uuid;
begin
  if tg_op = 'DELETE' then
    row_data := to_jsonb(old);
  else
    row_data := to_jsonb(new);
  end if;

  -- Every audited row carries org_id directly, including permission rows.
  -- This remains available when a membership is being deleted by cascade.
  audit_org_id := (row_data ->> 'org_id')::uuid;

  insert into public.audit_events(org_id, actor_user_id, action, resource_type, resource_id)
  values (
    audit_org_id,
    auth.uid(),
    lower(tg_op),
    tg_table_name,
    row_data ->> 'id'
  );

  if tg_op = 'DELETE' then return old; end if;
  return new;
end;
$$;
revoke all on function private.write_admin_audit_event() from public, anon, authenticated;

create trigger audit_products after insert or update or delete on public.products
for each row execute function private.write_admin_audit_event();
create trigger audit_enquiries after insert or update or delete on public.enquiries
for each row execute function private.write_admin_audit_event();
create trigger audit_support after insert or update or delete on public.support_tickets
for each row execute function private.write_admin_audit_event();
create trigger audit_content after insert or update or delete on public.content_pages
for each row execute function private.write_admin_audit_event();
create trigger audit_memberships after insert or update or delete on public.org_memberships
for each row execute function private.write_admin_audit_event();
create trigger audit_permissions after insert or update or delete on public.org_permissions
for each row execute function private.write_admin_audit_event();

-- A content publisher may publish, but cannot silently edit content without content.write.
create or replace function private.enforce_content_publish_permission()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  -- A publisher-only account may change workflow stage, never page content or metadata.
  if tg_op = 'UPDATE'
     and not private.has_org_permission(new.org_id, 'content.write')
     and (new.org_id, new.slug, new.language_code, new.title, new.body,
          new.revision, new.created_by, new.updated_by, new.created_at)
         is distinct from
         (old.org_id, old.slug, old.language_code, old.title, old.body,
          old.revision, old.created_by, old.updated_by, old.created_at) then
    raise exception 'content.write permission is required to modify page content or metadata';
  end if;

  if tg_op = 'UPDATE'
     and (new.slug, new.language_code, new.title, new.body)
         is distinct from (old.slug, old.language_code, old.title, old.body)
     and not private.has_org_permission(new.org_id, 'content.write') then
    raise exception 'content.write permission is required to edit page content';
  end if;

  if new.stage = 'published' then
    if tg_op = 'INSERT' then
      if not private.has_org_permission(new.org_id, 'content.publish') then
        raise exception 'content.publish permission is required to publish content';
      end if;
    elsif old.stage is distinct from 'published'
       and not private.has_org_permission(new.org_id, 'content.publish') then
      raise exception 'content.publish permission is required to publish content';
    end if;
  end if;

  return new;
end;
$$;
revoke all on function private.enforce_content_publish_permission() from public, anon, authenticated;
create trigger enforce_content_publish_permission
before insert or update on public.content_pages
for each row execute function private.enforce_content_publish_permission();

-- RLS plus explicit grants: no anonymous API access.
alter table public.organizations enable row level security;
alter table public.admin_profiles enable row level security;
alter table public.org_memberships enable row level security;
alter table public.org_permissions enable row level security;
alter table public.products enable row level security;
alter table public.enquiries enable row level security;
alter table public.support_tickets enable row level security;
alter table public.content_pages enable row level security;
alter table public.audit_events enable row level security;

revoke all on public.organizations, public.admin_profiles, public.org_memberships,
  public.org_permissions, public.products, public.enquiries, public.support_tickets,
  public.content_pages, public.audit_events from anon, authenticated;

grant select on public.organizations to authenticated;
grant update (name) on public.organizations to authenticated;
grant select on public.admin_profiles to authenticated;
grant update (display_name) on public.admin_profiles to authenticated;
grant select, insert, update, delete on public.org_memberships, public.org_permissions to authenticated;
grant select, insert, update, delete on public.products, public.enquiries,
  public.support_tickets, public.content_pages to authenticated;
grant select on public.audit_events to authenticated;

create policy organizations_read_member on public.organizations
for select to authenticated using ((select private.is_org_member(id)));
create policy organizations_update_founder on public.organizations
for update to authenticated
using ((select private.has_org_permission(id, 'team.manage')))
with check ((select private.has_org_permission(id, 'team.manage')));

create policy profiles_read_self_or_team on public.admin_profiles
for select to authenticated
using (
  user_id = (select auth.uid())
  or exists (
    select 1 from public.org_memberships m
    where m.user_id = admin_profiles.user_id
      and m.status = 'active'
      and (select private.has_org_permission(m.org_id, 'team.read'))
  )
);
create policy profiles_update_self on public.admin_profiles
for update to authenticated
using (user_id = (select auth.uid()))
with check (user_id = (select auth.uid()));

create policy memberships_read_self_or_team on public.org_memberships
for select to authenticated
using (
  user_id = (select auth.uid())
  or (select private.has_org_permission(org_id, 'team.read'))
);
create policy memberships_insert_founder on public.org_memberships
for insert to authenticated
with check ((select private.has_org_permission(org_id, 'team.manage')));
create policy memberships_update_founder on public.org_memberships
for update to authenticated
using ((select private.has_org_permission(org_id, 'team.manage')))
with check ((select private.has_org_permission(org_id, 'team.manage')));
create policy memberships_delete_founder on public.org_memberships
for delete to authenticated
using ((select private.has_org_permission(org_id, 'team.manage')));

create policy permissions_read_self_or_founder on public.org_permissions
for select to authenticated
using (
  exists (
    select 1 from public.org_memberships m
    where m.id = org_permissions.membership_id
      and (m.user_id = (select auth.uid())
        or (select private.has_org_permission(m.org_id, 'team.manage')))
  )
);
create policy permissions_insert_founder on public.org_permissions
for insert to authenticated
with check (
  exists (
    select 1 from public.org_memberships m
    where m.id = org_permissions.membership_id
      and (select private.has_org_permission(m.org_id, 'team.manage'))
  )
);
create policy permissions_update_founder on public.org_permissions
for update to authenticated
using (
  exists (
    select 1 from public.org_memberships m
    where m.id = org_permissions.membership_id
      and (select private.has_org_permission(m.org_id, 'team.manage'))
  )
)
with check (
  exists (
    select 1 from public.org_memberships m
    where m.id = org_permissions.membership_id
      and (select private.has_org_permission(m.org_id, 'team.manage'))
  )
);
create policy permissions_delete_founder on public.org_permissions
for delete to authenticated
using (
  exists (
    select 1 from public.org_memberships m
    where m.id = org_permissions.membership_id
      and (select private.has_org_permission(m.org_id, 'team.manage'))
  )
);

create policy products_read on public.products
for select to authenticated
using (
  (visibility = 'public' and (select private.is_org_member(org_id)))
  or (select private.has_org_permission(org_id, 'products.read'))
  or (select private.has_org_permission(org_id, 'products.write'))
);
create policy products_insert on public.products
for insert to authenticated
with check ((select private.has_org_permission(org_id, 'products.write')));
create policy products_update on public.products
for update to authenticated
using ((select private.has_org_permission(org_id, 'products.write')))
with check ((select private.has_org_permission(org_id, 'products.write')));
create policy products_delete on public.products
for delete to authenticated
using ((select private.has_org_permission(org_id, 'products.write')));

create policy enquiries_read on public.enquiries
for select to authenticated
using (
  (select private.has_org_permission(org_id, 'enquiries.read'))
  or (select private.has_org_permission(org_id, 'enquiries.write'))
);
create policy enquiries_insert on public.enquiries
for insert to authenticated
with check ((select private.has_org_permission(org_id, 'enquiries.write')));
create policy enquiries_update on public.enquiries
for update to authenticated
using ((select private.has_org_permission(org_id, 'enquiries.write')))
with check ((select private.has_org_permission(org_id, 'enquiries.write')));
create policy enquiries_delete on public.enquiries
for delete to authenticated
using ((select private.has_org_permission(org_id, 'enquiries.write')));

create policy support_read on public.support_tickets
for select to authenticated
using (
  (select private.has_org_permission(org_id, 'support.read'))
  or (select private.has_org_permission(org_id, 'support.write'))
);
create policy support_insert on public.support_tickets
for insert to authenticated
with check ((select private.has_org_permission(org_id, 'support.write')));
create policy support_update on public.support_tickets
for update to authenticated
using ((select private.has_org_permission(org_id, 'support.write')))
with check ((select private.has_org_permission(org_id, 'support.write')));
create policy support_delete on public.support_tickets
for delete to authenticated
using ((select private.has_org_permission(org_id, 'support.write')));

create policy content_read on public.content_pages
for select to authenticated
using (
  (select private.has_org_permission(org_id, 'content.read'))
  or (select private.has_org_permission(org_id, 'content.write'))
  or (select private.has_org_permission(org_id, 'content.publish'))
);
create policy content_insert on public.content_pages
for insert to authenticated
with check ((select private.has_org_permission(org_id, 'content.write')));
create policy content_update on public.content_pages
for update to authenticated
using (
  (select private.has_org_permission(org_id, 'content.write'))
  or (select private.has_org_permission(org_id, 'content.publish'))
)
with check (
  (select private.has_org_permission(org_id, 'content.write'))
  or (select private.has_org_permission(org_id, 'content.publish'))
);
create policy content_delete on public.content_pages
for delete to authenticated
using ((select private.has_org_permission(org_id, 'content.write')));

create policy audit_read on public.audit_events
for select to authenticated
using ((select private.has_org_permission(org_id, 'audit.read')));

-- Authenticated users receive no direct audit write grant or policy.
