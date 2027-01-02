-- SMARTEJ TECHNOLOGIES: department-scoped Manager access and assigned-task Staff access.
-- Additive follow-up to 202612310001_admin_foundation.sql.
-- Apply only to a dedicated development database after review and successful tests.

alter table public.org_permissions
  drop constraint if exists org_permissions_permission_check;
alter table public.org_permissions
  add constraint org_permissions_permission_check check (permission in (
    'team.read','team.manage','tasks.assign',
    'products.read','products.write',
    'enquiries.read','enquiries.write','support.read','support.write',
    'content.read','content.write','content.publish',
    'reports.read','reports.export','audit.read'
  ));

create table public.org_departments (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references public.organizations(id) on delete cascade,
  name text not null check (char_length(trim(name)) between 2 and 80),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  unique (id, org_id),
  unique (org_id, name)
);

create table public.membership_department_scopes (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  membership_id uuid not null,
  department_id uuid not null,
  created_at timestamptz not null default now(),
  unique (membership_id, department_id),
  foreign key (membership_id, org_id)
    references public.org_memberships(id, org_id) on delete cascade,
  foreign key (department_id, org_id)
    references public.org_departments(id, org_id) on delete cascade
);

alter table public.products add column department_id uuid;
alter table public.enquiries add column department_id uuid;
alter table public.support_tickets add column department_id uuid;
alter table public.content_pages add column department_id uuid;

alter table public.products add constraint products_department_org_fk
  foreign key (department_id, org_id) references public.org_departments(id, org_id) on delete restrict;
alter table public.enquiries add constraint enquiries_department_org_fk
  foreign key (department_id, org_id) references public.org_departments(id, org_id) on delete restrict;
alter table public.support_tickets add constraint support_department_org_fk
  foreign key (department_id, org_id) references public.org_departments(id, org_id) on delete restrict;
alter table public.content_pages add constraint content_department_org_fk
  foreign key (department_id, org_id) references public.org_departments(id, org_id) on delete restrict;

create table public.resource_task_assignments (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null,
  department_id uuid not null,
  resource_type text not null check (resource_type in ('products','enquiries','support_tickets','content_pages')),
  resource_id uuid not null,
  assignee_membership_id uuid not null,
  assigned_by_membership_id uuid not null,
  created_at timestamptz not null default now(),
  unique (org_id, resource_type, resource_id, assignee_membership_id),
  foreign key (department_id, org_id)
    references public.org_departments(id, org_id) on delete cascade,
  foreign key (assignee_membership_id, org_id)
    references public.org_memberships(id, org_id) on delete cascade,
  foreign key (assigned_by_membership_id, org_id)
    references public.org_memberships(id, org_id) on delete cascade
);

create index membership_department_scope_lookup
  on public.membership_department_scopes(membership_id, department_id);
create index task_assignment_assignee_lookup
  on public.resource_task_assignments(assignee_membership_id, org_id, resource_type, resource_id);
create index task_assignment_resource_lookup
  on public.resource_task_assignments(org_id, resource_type, resource_id);

-- Department scopes are granted only by a Founder. The assigned member must be
-- an active Manager or Staff member in the same organization.
create or replace function private.validate_department_scope_grant()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare target_role text; target_status text;
begin
  select role, status into target_role, target_status
  from public.org_memberships
  where id = new.membership_id and org_id = new.org_id;
  if target_role not in ('manager','staff') or target_status <> 'active' then
    raise exception 'Department scope may only be granted to an active Manager or Staff member';
  end if;
  return new;
end;
$$;
revoke all on function private.validate_department_scope_grant() from public, anon, authenticated;
create trigger validate_department_scope_grant
before insert or update on public.membership_department_scopes
for each row execute function private.validate_department_scope_grant();

-- A task assignment must point to a real resource in the same organization
-- and department, and only an active Staff member may receive it.
create or replace function private.validate_resource_task_assignment()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare target_role text; target_status text; resource_exists boolean := false;
begin
  select role, status into target_role, target_status
  from public.org_memberships
  where id = new.assignee_membership_id and org_id = new.org_id;
  if target_role <> 'staff' or target_status <> 'active' then
    raise exception 'Tasks may only be assigned to active Staff members';
  end if;
  if not exists (
    select 1 from public.membership_department_scopes ds
    where ds.membership_id = new.assignee_membership_id
      and ds.org_id = new.org_id
      and ds.department_id = new.department_id
  ) then
    raise exception 'Staff member must have Founder-granted scope for the assigned department';
  end if;

  if new.resource_type = 'products' then
    select exists(select 1 from public.products r where r.id=new.resource_id and r.org_id=new.org_id and r.department_id=new.department_id) into resource_exists;
  elsif new.resource_type = 'enquiries' then
    select exists(select 1 from public.enquiries r where r.id=new.resource_id and r.org_id=new.org_id and r.department_id=new.department_id) into resource_exists;
  elsif new.resource_type = 'support_tickets' then
    select exists(select 1 from public.support_tickets r where r.id=new.resource_id and r.org_id=new.org_id and r.department_id=new.department_id) into resource_exists;
  elsif new.resource_type = 'content_pages' then
    select exists(select 1 from public.content_pages r where r.id=new.resource_id and r.org_id=new.org_id and r.department_id=new.department_id) into resource_exists;
  end if;

  if not resource_exists then
    raise exception 'Task assignment resource must exist in the same organization and department';
  end if;
  return new;
end;
$$;
revoke all on function private.validate_resource_task_assignment() from public, anon, authenticated;
create trigger validate_resource_task_assignment
before insert or update on public.resource_task_assignments
for each row execute function private.validate_resource_task_assignment();

-- Manager permission is the intersection of an explicit module permission and
-- a Founder-granted department scope. Founder remains organization-wide.
create or replace function private.has_scoped_org_permission(
  target_org uuid, target_department uuid, required_permission text
)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.org_memberships m
    where m.org_id = target_org
      and m.user_id = (select auth.uid())
      and m.status = 'active'
      and (
        m.role = 'founder'
        or (
          m.role = 'manager'
          and target_department is not null
          and exists (
            select 1 from public.membership_department_scopes ds
            where ds.membership_id = m.id
              and ds.org_id = m.org_id
              and ds.department_id = target_department
          )
          and exists (
            select 1 from public.org_permissions p
            where p.membership_id = m.id
              and p.org_id = m.org_id
              and p.permission = required_permission
          )
        )
      )
  );
$$;
revoke all on function private.has_scoped_org_permission(uuid,uuid,text) from public, anon;
grant execute on function private.has_scoped_org_permission(uuid,uuid,text) to authenticated;


create or replace function private.member_has_department_scope(
  target_membership uuid, target_org uuid, target_department uuid
)
returns boolean language sql stable security definer set search_path = ''
as $$
  select private.has_scoped_org_permission(target_org,target_department,'tasks.assign')
    and exists (
      select 1 from public.membership_department_scopes ds
      where ds.membership_id=target_membership
        and ds.org_id=target_org
        and ds.department_id=target_department
    );
$$;
revoke all on function private.member_has_department_scope(uuid,uuid,uuid) from public, anon;
grant execute on function private.member_has_department_scope(uuid,uuid,uuid) to authenticated;

-- Staff access requires both an explicit module permission and a task assignment
-- for this exact resource. A task assignment never grants access to other rows.
create or replace function private.is_assigned_staff_resource(
  target_org uuid, target_department uuid, target_resource_type text, target_resource_id uuid
)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1
    from public.org_memberships m
    join public.resource_task_assignments a
      on a.assignee_membership_id = m.id
     and a.org_id = m.org_id
    where m.org_id = target_org
      and m.user_id = (select auth.uid())
      and m.role = 'staff'
      and m.status = 'active'
      and a.department_id = target_department
      and a.resource_type = target_resource_type
      and a.resource_id = target_resource_id
      and exists (
        select 1 from public.membership_department_scopes ds
        where ds.membership_id = m.id
          and ds.org_id = m.org_id
          and ds.department_id = target_department
      )
  );
$$;
revoke all on function private.is_assigned_staff_resource(uuid,uuid,text,uuid) from public, anon;
grant execute on function private.is_assigned_staff_resource(uuid,uuid,text,uuid) to authenticated;

-- Department administration is Founder-only; members can see only departments
-- to which they have an explicit scope.
alter table public.org_departments enable row level security;
alter table public.membership_department_scopes enable row level security;
alter table public.resource_task_assignments enable row level security;
revoke all on public.org_departments, public.membership_department_scopes,
  public.resource_task_assignments from anon, authenticated;
grant select, insert, update, delete on public.org_departments to authenticated;
grant select, insert, delete on public.membership_department_scopes to authenticated;
grant select, insert, delete on public.resource_task_assignments to authenticated;

create policy departments_read_scoped on public.org_departments
for select to authenticated using (
  (select private.has_org_permission(org_id, 'team.manage'))
  or exists (
    select 1 from public.membership_department_scopes ds
    join public.org_memberships m on m.id=ds.membership_id and m.org_id=ds.org_id
    where ds.org_id=org_departments.org_id
      and ds.department_id=org_departments.id
      and m.user_id=(select auth.uid()) and m.status='active'
  )
);
create policy departments_insert_founder on public.org_departments
for insert to authenticated with check ((select private.has_org_permission(org_id,'team.manage')));
create policy departments_update_founder on public.org_departments
for update to authenticated using ((select private.has_org_permission(org_id,'team.manage')))
with check ((select private.has_org_permission(org_id,'team.manage')));
create policy departments_delete_founder on public.org_departments
for delete to authenticated using ((select private.has_org_permission(org_id,'team.manage')));

create policy department_scopes_read_self_or_founder on public.membership_department_scopes
for select to authenticated using (
  exists(select 1 from public.org_memberships m where m.id=membership_department_scopes.membership_id and m.user_id=(select auth.uid()))
  or (select private.has_org_permission(org_id,'team.manage'))
);
create policy department_scopes_insert_founder on public.membership_department_scopes
for insert to authenticated with check ((select private.has_org_permission(org_id,'team.manage')));
create policy department_scopes_delete_founder on public.membership_department_scopes
for delete to authenticated using ((select private.has_org_permission(org_id,'team.manage')));

create policy task_assignments_read_scope on public.resource_task_assignments
for select to authenticated using (
  exists(select 1 from public.org_memberships m where m.id=assignee_membership_id and m.user_id=(select auth.uid()))
  or (select private.has_scoped_org_permission(org_id,department_id,'tasks.assign'))
);
create policy task_assignments_insert_manager_or_founder on public.resource_task_assignments
for insert to authenticated with check (
  (select private.has_scoped_org_permission(org_id,department_id,'tasks.assign'))
  and (select private.member_has_department_scope(
    assignee_membership_id, resource_task_assignments.org_id, resource_task_assignments.department_id
  ))
  and exists (
    select 1 from public.org_memberships assigner
    where assigner.id=assigned_by_membership_id and assigner.org_id=resource_task_assignments.org_id
      and assigner.user_id=(select auth.uid()) and assigner.status='active'
  )
);
create policy task_assignments_delete_manager_or_founder on public.resource_task_assignments
for delete to authenticated using (
  (select private.has_scoped_org_permission(org_id,department_id,'tasks.assign'))
);

-- Replace organization-wide CRUD policies with department/task-aware checks.
drop policy if exists products_read on public.products;
drop policy if exists products_insert on public.products;
drop policy if exists products_update on public.products;
drop policy if exists products_delete on public.products;
create policy products_read_scoped on public.products for select to authenticated using (
  (select private.has_scoped_org_permission(org_id,department_id,'products.read'))
  or (select private.has_scoped_org_permission(org_id,department_id,'products.write'))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'products',id))
      and (select private.has_org_permission(org_id,'products.read')))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'products',id))
      and (select private.has_org_permission(org_id,'products.write')))
);
create policy products_insert_scoped on public.products for insert to authenticated
with check ((select private.has_scoped_org_permission(org_id,department_id,'products.write')));
create policy products_update_scoped on public.products for update to authenticated
using (
  (select private.has_scoped_org_permission(org_id,department_id,'products.write'))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'products',id))
      and (select private.has_org_permission(org_id,'products.write')))
)
with check (
  (select private.has_scoped_org_permission(org_id,department_id,'products.write'))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'products',id))
      and (select private.has_org_permission(org_id,'products.write')))
);
create policy products_delete_scoped on public.products for delete to authenticated
using ((select private.has_scoped_org_permission(org_id,department_id,'products.write')));

drop policy if exists enquiries_read on public.enquiries;
drop policy if exists enquiries_insert on public.enquiries;
drop policy if exists enquiries_update on public.enquiries;
drop policy if exists enquiries_delete on public.enquiries;
create policy enquiries_read_scoped on public.enquiries for select to authenticated using (
  (select private.has_scoped_org_permission(org_id,department_id,'enquiries.read'))
  or (select private.has_scoped_org_permission(org_id,department_id,'enquiries.write'))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'enquiries',id))
      and (select private.has_org_permission(org_id,'enquiries.read')))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'enquiries',id))
      and (select private.has_org_permission(org_id,'enquiries.write')))
);
create policy enquiries_insert_scoped on public.enquiries for insert to authenticated
with check ((select private.has_scoped_org_permission(org_id,department_id,'enquiries.write')));
create policy enquiries_update_scoped on public.enquiries for update to authenticated
using (
  (select private.has_scoped_org_permission(org_id,department_id,'enquiries.write'))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'enquiries',id))
      and (select private.has_org_permission(org_id,'enquiries.write')))
)
with check (
  (select private.has_scoped_org_permission(org_id,department_id,'enquiries.write'))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'enquiries',id))
      and (select private.has_org_permission(org_id,'enquiries.write')))
);
create policy enquiries_delete_scoped on public.enquiries for delete to authenticated
using ((select private.has_scoped_org_permission(org_id,department_id,'enquiries.write')));

drop policy if exists support_read on public.support_tickets;
drop policy if exists support_insert on public.support_tickets;
drop policy if exists support_update on public.support_tickets;
drop policy if exists support_delete on public.support_tickets;
create policy support_read_scoped on public.support_tickets for select to authenticated using (
  (select private.has_scoped_org_permission(org_id,department_id,'support.read'))
  or (select private.has_scoped_org_permission(org_id,department_id,'support.write'))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'support_tickets',id))
      and (select private.has_org_permission(org_id,'support.read')))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'support_tickets',id))
      and (select private.has_org_permission(org_id,'support.write')))
);
create policy support_insert_scoped on public.support_tickets for insert to authenticated
with check ((select private.has_scoped_org_permission(org_id,department_id,'support.write')));
create policy support_update_scoped on public.support_tickets for update to authenticated
using (
  (select private.has_scoped_org_permission(org_id,department_id,'support.write'))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'support_tickets',id))
      and (select private.has_org_permission(org_id,'support.write')))
)
with check (
  (select private.has_scoped_org_permission(org_id,department_id,'support.write'))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'support_tickets',id))
      and (select private.has_org_permission(org_id,'support.write')))
);
create policy support_delete_scoped on public.support_tickets for delete to authenticated
using ((select private.has_scoped_org_permission(org_id,department_id,'support.write')));

drop policy if exists content_read on public.content_pages;
drop policy if exists content_insert on public.content_pages;
drop policy if exists content_update on public.content_pages;
drop policy if exists content_delete on public.content_pages;
create policy content_read_scoped on public.content_pages for select to authenticated using (
  (select private.has_scoped_org_permission(org_id,department_id,'content.read'))
  or (select private.has_scoped_org_permission(org_id,department_id,'content.write'))
  or (select private.has_scoped_org_permission(org_id,department_id,'content.publish'))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'content_pages',id))
      and (select private.has_org_permission(org_id,'content.read')))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'content_pages',id))
      and (select private.has_org_permission(org_id,'content.write')))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'content_pages',id))
      and (select private.has_org_permission(org_id,'content.publish')))
);
create policy content_insert_scoped on public.content_pages for insert to authenticated
with check ((select private.has_scoped_org_permission(org_id,department_id,'content.write')));
create policy content_update_scoped on public.content_pages for update to authenticated
using (
  (select private.has_scoped_org_permission(org_id,department_id,'content.write'))
  or (select private.has_scoped_org_permission(org_id,department_id,'content.publish'))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'content_pages',id))
      and (select private.has_org_permission(org_id,'content.write')))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'content_pages',id))
      and (select private.has_org_permission(org_id,'content.publish')))
)
with check (
  (select private.has_scoped_org_permission(org_id,department_id,'content.write'))
  or (select private.has_scoped_org_permission(org_id,department_id,'content.publish'))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'content_pages',id))
      and (select private.has_org_permission(org_id,'content.write')))
  or ((select private.is_assigned_staff_resource(org_id,department_id,'content_pages',id))
      and (select private.has_org_permission(org_id,'content.publish')))
);
create policy content_delete_scoped on public.content_pages for delete to authenticated
using ((select private.has_scoped_org_permission(org_id,department_id,'content.write')));

-- Audit every department, scope and task assignment mutation.
create trigger audit_departments after insert or update or delete on public.org_departments
for each row execute function private.write_admin_audit_event();
create trigger audit_department_scopes after insert or update or delete on public.membership_department_scopes
for each row execute function private.write_admin_audit_event();
create trigger audit_task_assignments after insert or update or delete on public.resource_task_assignments
for each row execute function private.write_admin_audit_event();

-- Protect identity/scope columns against client-side changes on task-assigned resources.
create or replace function private.prevent_staff_resource_scope_change()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if (new.org_id, new.department_id, new.id) is distinct from (old.org_id, old.department_id, old.id)
     and not private.has_scoped_org_permission(new.org_id,new.department_id,
       case tg_table_name
         when 'products' then 'products.write'
         when 'enquiries' then 'enquiries.write'
         when 'support_tickets' then 'support.write'
         else 'content.write'
       end) then
    raise exception 'Only Founder or a scoped Manager may change resource organization/department identity';
  end if;
  return new;
end;
$$;
revoke all on function private.prevent_staff_resource_scope_change() from public, anon, authenticated;
create trigger protect_products_scope before update on public.products
for each row execute function private.prevent_staff_resource_scope_change();
create trigger protect_enquiries_scope before update on public.enquiries
for each row execute function private.prevent_staff_resource_scope_change();
create trigger protect_support_scope before update on public.support_tickets
for each row execute function private.prevent_staff_resource_scope_change();
create trigger protect_content_scope before update on public.content_pages
for each row execute function private.prevent_staff_resource_scope_change();

-- Audit access remains Founder-only until audit events carry department scope.
drop policy if exists audit_read on public.audit_events;
create policy audit_read_founder_only on public.audit_events
for select to authenticated
using ((select private.has_org_permission(org_id,'team.manage')));


-- Security-definer helper is required here because target membership scope rows
-- are intentionally not directly readable by Managers through table RLS.
create or replace function private.manager_can_read_member(target_org uuid, target_user uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1
    from public.org_memberships viewer
    join public.org_permissions vp
      on vp.membership_id=viewer.id and vp.org_id=viewer.org_id
     and vp.permission='team.read'
    join public.membership_department_scopes viewer_scope
      on viewer_scope.membership_id=viewer.id and viewer_scope.org_id=viewer.org_id
    join public.org_memberships target
      on target.user_id=target_user and target.org_id=viewer.org_id
     and target.status='active'
    join public.membership_department_scopes target_scope
      on target_scope.membership_id=target.id
     and target_scope.org_id=target.org_id
     and target_scope.department_id=viewer_scope.department_id
    where viewer.org_id=target_org
      and viewer.user_id=(select auth.uid())
      and viewer.role='manager' and viewer.status='active'
  );
$$;
revoke all on function private.manager_can_read_member(uuid,uuid) from public, anon;
grant execute on function private.manager_can_read_member(uuid,uuid) to authenticated;

drop policy if exists profiles_read_self_or_team on public.admin_profiles;
drop policy if exists profiles_read_self_or_scoped_team on public.admin_profiles;
create policy profiles_read_self_or_scoped_team on public.admin_profiles
for select to authenticated using (
  user_id = (select auth.uid())
  or exists (
    select 1 from public.org_memberships target
    where target.user_id=admin_profiles.user_id
      and private.manager_can_read_member(target.org_id, admin_profiles.user_id)
  )
);

drop policy if exists memberships_read_self_or_team on public.org_memberships;
drop policy if exists memberships_read_self_or_scoped_team on public.org_memberships;
create policy memberships_read_self_or_scoped_team on public.org_memberships
for select to authenticated using (
  user_id = (select auth.uid())
  or (select private.has_org_permission(org_id,'team.manage'))
  or (select private.manager_can_read_member(org_id,user_id))
);

-- Harden the last-Founder guard by branching before referencing NEW on DELETE.
create or replace function private.protect_last_active_founder()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare remaining_founders integer;
begin
  if tg_op = 'DELETE' then
    if old.role = 'founder' and old.status = 'active' then
      select count(*) into remaining_founders
      from public.org_memberships m
      where m.org_id=old.org_id and m.role='founder'
        and m.status='active' and m.id<>old.id;
      if remaining_founders = 0 then
        raise exception 'An organization must retain at least one active Founder';
      end if;
    end if;
    return old;
  end if;

  if old.role = 'founder' and old.status = 'active'
     and (new.role <> 'founder' or new.status <> 'active') then
    select count(*) into remaining_founders
    from public.org_memberships m
    where m.org_id=old.org_id and m.role='founder'
      and m.status='active' and m.id<>old.id;
    if remaining_founders = 0 then
      raise exception 'An organization must retain at least one active Founder';
    end if;
  end if;
  return new;
end;
$$;
revoke all on function private.protect_last_active_founder() from public, anon, authenticated;
