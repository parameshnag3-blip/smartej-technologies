-- Cover foreign keys identified by Supabase's database performance advisor.
-- Safe additive indexes; no data is modified.
create index if not exists audit_events_actor_user_id_idx on public.audit_events(actor_user_id);
create index if not exists content_pages_department_org_idx on public.content_pages(department_id, org_id);
create index if not exists content_pages_created_by_idx on public.content_pages(created_by);
create index if not exists content_pages_updated_by_idx on public.content_pages(updated_by);
create index if not exists enquiries_assigned_to_idx on public.enquiries(assigned_to);
create index if not exists enquiries_department_org_idx on public.enquiries(department_id, org_id);
create index if not exists membership_department_scopes_department_org_idx on public.membership_department_scopes(department_id, org_id);
create index if not exists membership_department_scopes_membership_org_idx on public.membership_department_scopes(membership_id, org_id);
create index if not exists org_permissions_membership_org_idx on public.org_permissions(membership_id, org_id);
create index if not exists products_created_by_idx on public.products(created_by);
create index if not exists products_department_org_idx on public.products(department_id, org_id);
create index if not exists task_assignments_assigned_by_org_idx on public.resource_task_assignments(assigned_by_membership_id, org_id);
create index if not exists task_assignments_department_org_idx on public.resource_task_assignments(department_id, org_id);
create index if not exists support_tickets_department_org_idx on public.support_tickets(department_id, org_id);
create index if not exists support_tickets_assigned_to_idx on public.support_tickets(assigned_to);
