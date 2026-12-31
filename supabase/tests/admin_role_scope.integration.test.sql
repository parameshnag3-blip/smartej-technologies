begin;
select plan(40);

-- Run DML under the active role and return its SQLSTATE for precise denial checks.
create function pg_temp.sqlstate_for(statement text)
returns text language plpgsql as $fn$
declare code text;
begin
  execute statement;
  return '00000';
exception when others then
  get stacked diagnostics code = returned_sqlstate;
  return code;
end;
$fn$;

-- Isolated synthetic identities and records. No real customer data.
insert into auth.users (id, aud, role, email, encrypted_password, email_confirmed_at, raw_app_meta_data, raw_user_meta_data, created_at, updated_at)
values
 ('10000000-0000-4000-8000-000000000001','authenticated','authenticated','founder-test@smartej.invalid','',now(),'{}','{}',now(),now()),
 ('10000000-0000-4000-8000-000000000002','authenticated','authenticated','manager-test@smartej.invalid','',now(),'{}','{}',now(),now()),
 ('10000000-0000-4000-8000-000000000003','authenticated','authenticated','staff-test@smartej.invalid','',now(),'{}','{}',now(),now()),
 ('10000000-0000-4000-8000-000000000004','authenticated','authenticated','other-founder-test@smartej.invalid','',now(),'{}','{}',now(),now());

insert into public.organizations(id,name,slug)
values ('20000000-0000-4000-8000-000000000001','Authorization Test Org','authorization-test-org'),
 ('20000000-0000-4000-8000-000000000002','Other Test Org','other-test-org');

insert into public.org_memberships(id,org_id,user_id,role,status) values
 ('30000000-0000-4000-8000-000000000001','20000000-0000-4000-8000-000000000001','10000000-0000-4000-8000-000000000001','founder','active'),
 ('30000000-0000-4000-8000-000000000002','20000000-0000-4000-8000-000000000001','10000000-0000-4000-8000-000000000002','manager','active'),
 ('30000000-0000-4000-8000-000000000003','20000000-0000-4000-8000-000000000001','10000000-0000-4000-8000-000000000003','staff','active'),
 ('30000000-0000-4000-8000-000000000004','20000000-0000-4000-8000-000000000002','10000000-0000-4000-8000-000000000004','founder','active');

insert into public.org_permissions(org_id,membership_id,permission) values
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000002','team.read'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000002','tasks.assign'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000002','products.read'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000002','products.write'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000002','enquiries.read'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000002','enquiries.write'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000002','support.read'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000002','support.write'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000002','content.read'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000002','content.write'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000003','products.read'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000003','products.write'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000003','enquiries.read'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000003','enquiries.write'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000003','support.read'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000003','support.write'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000003','content.read'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000003','content.write');

insert into public.org_departments(id,org_id,name) values
 ('40000000-0000-4000-8000-000000000001','20000000-0000-4000-8000-000000000001','Sales'),
 ('40000000-0000-4000-8000-000000000002','20000000-0000-4000-8000-000000000001','Operations');

insert into public.membership_department_scopes(org_id,membership_id,department_id) values
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000002','40000000-0000-4000-8000-000000000001'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000003','40000000-0000-4000-8000-000000000001'),
 ('20000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000003','40000000-0000-4000-8000-000000000002');

insert into public.products(id,org_id,name,department_id) values
 ('50000000-0000-4000-8000-000000000001','20000000-0000-4000-8000-000000000001','Assigned Product','40000000-0000-4000-8000-000000000001'),
 ('50000000-0000-4000-8000-000000000002','20000000-0000-4000-8000-000000000001','Unassigned Product','40000000-0000-4000-8000-000000000001'),
 ('50000000-0000-4000-8000-000000000003','20000000-0000-4000-8000-000000000001','Other Department Product','40000000-0000-4000-8000-000000000002'),
 ('50000000-0000-4000-8000-000000000004','20000000-0000-4000-8000-000000000002','Other Organization Product',null);

insert into public.enquiries(id,org_id,reference_code,summary,department_id) values
 ('60000000-0000-4000-8000-000000000001','20000000-0000-4000-8000-000000000001','E-001','Assigned enquiry','40000000-0000-4000-8000-000000000001'),
 ('60000000-0000-4000-8000-000000000002','20000000-0000-4000-8000-000000000001','E-002','Other department enquiry','40000000-0000-4000-8000-000000000002');

insert into public.support_tickets(id,org_id,reference_code,summary,department_id) values
 ('70000000-0000-4000-8000-000000000001','20000000-0000-4000-8000-000000000001','S-001','Assigned ticket','40000000-0000-4000-8000-000000000001'),
 ('70000000-0000-4000-8000-000000000002','20000000-0000-4000-8000-000000000001','S-002','Other department ticket','40000000-0000-4000-8000-000000000002');

insert into public.content_pages(id,org_id,slug,language_code,title,department_id) values
 ('80000000-0000-4000-8000-000000000001','20000000-0000-4000-8000-000000000001','assigned-page','en','Assigned page','40000000-0000-4000-8000-000000000001'),
 ('80000000-0000-4000-8000-000000000002','20000000-0000-4000-8000-000000000001','other-page','en','Other department page','40000000-0000-4000-8000-000000000002');

insert into public.resource_task_assignments(org_id,department_id,resource_type,resource_id,assignee_membership_id,assigned_by_membership_id)
values ('20000000-0000-4000-8000-000000000001','40000000-0000-4000-8000-000000000001','products','50000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000003','30000000-0000-4000-8000-000000000001'),
       ('20000000-0000-4000-8000-000000000001','40000000-0000-4000-8000-000000000001','enquiries','60000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000003','30000000-0000-4000-8000-000000000001'),
       ('20000000-0000-4000-8000-000000000001','40000000-0000-4000-8000-000000000001','support_tickets','70000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000003','30000000-0000-4000-8000-000000000001'),
       ('20000000-0000-4000-8000-000000000001','40000000-0000-4000-8000-000000000001','content_pages','80000000-0000-4000-8000-000000000001','30000000-0000-4000-8000-000000000003','30000000-0000-4000-8000-000000000001');

-- Manager: explicit permissions + own department scope, never organization-wide.
set local role authenticated;
select set_config('request.jwt.claim.sub','10000000-0000-4000-8000-000000000002',true);
select set_config('request.jwt.claims','{"sub":"10000000-0000-4000-8000-000000000002","role":"authenticated"}',true);
select is((select count(*)::int from public.products),2,'Manager sees only products in assigned department');
select is((select count(*)::int from public.products where org_id='20000000-0000-4000-8000-000000000002'),0,'Manager cannot read another organization');
select ok(private.member_has_department_scope('30000000-0000-4000-8000-000000000003','20000000-0000-4000-8000-000000000001','40000000-0000-4000-8000-000000000001'),'Manager can validate an assignee scope in own department');
select ok(not private.member_has_department_scope('30000000-0000-4000-8000-000000000003','20000000-0000-4000-8000-000000000001','40000000-0000-4000-8000-000000000002'),'Manager cannot inspect scopes outside own department');
select is((select count(*)::int from public.enquiries),1,'Manager sees only enquiries in assigned department');
select is((select count(*)::int from public.support_tickets),1,'Manager sees only support tickets in assigned department');
select is((select count(*)::int from public.content_pages),1,'Manager sees only content in assigned department');
select is((select count(*)::int from public.org_memberships),2,'Manager sees only team members in shared department');
select ok(not private.has_org_permission('20000000-0000-4000-8000-000000000001','team.manage'),'Manager cannot manage team permissions');
select lives_ok($$insert into public.resource_task_assignments(org_id,department_id,resource_type,resource_id,assignee_membership_id,assigned_by_membership_id)
 values ('20000000-0000-4000-8000-000000000001','40000000-0000-4000-8000-000000000001','products','50000000-0000-4000-8000-000000000002','30000000-0000-4000-8000-000000000003','30000000-0000-4000-8000-000000000002')$$,'Manager can assign a scoped task to Staff in the same department');
select is(pg_temp.sqlstate_for($q$insert into public.resource_task_assignments(org_id,department_id,resource_type,resource_id,assignee_membership_id,assigned_by_membership_id)
 values ('20000000-0000-4000-8000-000000000001','40000000-0000-4000-8000-000000000002','products','50000000-0000-4000-8000-000000000003','30000000-0000-4000-8000-000000000003','30000000-0000-4000-8000-000000000002')$q$), '42501','Manager cannot assign work outside own department even when Staff has that scope');

-- Manager CRUD is limited to the Manager's own department.
update public.products set name='Manager updated assigned department product'
where id='50000000-0000-4000-8000-000000000001';
select is((select count(*)::int from public.products
 where id='50000000-0000-4000-8000-000000000001'
 and name='Manager updated assigned department product'),1,'Manager can update a product in the assigned department');
update public.products set name='Forbidden cross-department update'
where id='50000000-0000-4000-8000-000000000003';
reset role;
set local role authenticated;
select set_config('request.jwt.claim.sub','10000000-0000-4000-8000-000000000001',true);
select set_config('request.jwt.claims','{"sub":"10000000-0000-4000-8000-000000000001","role":"authenticated"}',true);
select is((select count(*)::int from public.products
 where id='50000000-0000-4000-8000-000000000003'
 and name='Other Department Product'),1,'Manager cannot update a product in another department');
reset role;
set local role authenticated;
select set_config('request.jwt.claim.sub','10000000-0000-4000-8000-000000000002',true);
select set_config('request.jwt.claims','{"sub":"10000000-0000-4000-8000-000000000002","role":"authenticated"}',true);
delete from public.products where id='50000000-0000-4000-8000-000000000003';
reset role;
set local role authenticated;
select set_config('request.jwt.claim.sub','10000000-0000-4000-8000-000000000001',true);
select set_config('request.jwt.claims','{"sub":"10000000-0000-4000-8000-000000000001","role":"authenticated"}',true);
select is((select count(*)::int from public.products
 where id='50000000-0000-4000-8000-000000000003'),1,'Manager cannot delete a product in another department');
reset role;
set local role authenticated;
select set_config('request.jwt.claim.sub','10000000-0000-4000-8000-000000000002',true);
select set_config('request.jwt.claims','{"sub":"10000000-0000-4000-8000-000000000002","role":"authenticated"}',true);
select is(pg_temp.sqlstate_for($q$insert into public.products(id,org_id,name,department_id)
 values ('50000000-0000-4000-8000-000000000006','20000000-0000-4000-8000-000000000001','Forbidden out-of-scope product','40000000-0000-4000-8000-000000000002')$,
 '42501',null,'Manager cannot create a product outside the assigned department');
select ok(not private.has_scoped_org_permission('20000000-0000-4000-8000-000000000001','40000000-0000-4000-8000-000000000002','products.write'),
 'Manager has no product write scope in another department');

-- Add a same-department product without a task assignment for negative Staff CRUD checks.
reset role;
set local role authenticated;
select set_config('request.jwt.claim.sub','10000000-0000-4000-8000-000000000001',true);
select set_config('request.jwt.claims','{"sub":"10000000-0000-4000-8000-000000000001","role":"authenticated"}',true);
insert into public.products(id,org_id,name,department_id)
values ('50000000-0000-4000-8000-000000000005','20000000-0000-4000-8000-000000000001','Unassigned Same Department Product','40000000-0000-4000-8000-000000000001');

-- Staff: only explicitly assigned rows, and no team/department administration.
reset role;
set local role authenticated;
select set_config('request.jwt.claim.sub','10000000-0000-4000-8000-000000000003',true);
select set_config('request.jwt.claims','{"sub":"10000000-0000-4000-8000-000000000003","role":"authenticated"}',true);
select is((select count(*)::int from public.products),2,'Staff sees only assigned products and not the unassigned other-department product');
select is((select count(*)::int from public.products where org_id='20000000-0000-4000-8000-000000000002'),0,'Staff cannot read another organization');
select ok(not private.member_has_department_scope('30000000-0000-4000-8000-000000000002','20000000-0000-4000-8000-000000000001','40000000-0000-4000-8000-000000000001'),'Staff cannot inspect another member department scope');
select is((select count(*)::int from public.enquiries),1,'Staff sees only assigned enquiry');
select is((select count(*)::int from public.support_tickets),1,'Staff sees only assigned support ticket');
select is((select count(*)::int from public.content_pages),1,'Staff sees only assigned content page');
select is((select count(*)::int from public.org_memberships),1,'Staff sees only own membership');
select ok(not private.has_org_permission('20000000-0000-4000-8000-000000000001','team.manage'),'Staff cannot manage team permissions');
select ok(not private.has_org_permission('20000000-0000-4000-8000-000000000001','tasks.assign'),'Staff cannot assign tasks');
select is(pg_temp.sqlstate_for($q$insert into public.org_departments(org_id,name) values ('20000000-0000-4000-8000-000000000001','Staff forbidden')$q$), '42501','Staff cannot create departments');

-- Staff can update an exact assignment, but cannot create, delete, or access unassigned rows.
update public.products set name='Staff completed assigned product task'
where id='50000000-0000-4000-8000-000000000001';
select is((select count(*)::int from public.products
 where id='50000000-0000-4000-8000-000000000001'
 and name='Staff completed assigned product task'),1,'Staff can update an explicitly assigned product');
update public.products set name='Forbidden unassigned update'
where id='50000000-0000-4000-8000-000000000005';
select is((select count(*)::int from public.products
 where id='50000000-0000-4000-8000-000000000005'
 and name='Unassigned Same Department Product'),0,'Staff cannot update an unassigned product in their department');
delete from public.products where id='50000000-0000-4000-8000-000000000001';
select is((select count(*)::int from public.products
 where id='50000000-0000-4000-8000-000000000001'),1,'Staff cannot delete even an assigned product');
select is(pg_temp.sqlstate_for($q$insert into public.products(id,org_id,name,department_id)
 values ('50000000-0000-4000-8000-000000000007','20000000-0000-4000-8000-000000000001','Staff forbidden product','40000000-0000-4000-8000-000000000001')$q$), '42501','Staff cannot create products without Founder or Manager scope');
select ok(not private.is_assigned_staff_resource('20000000-0000-4000-8000-000000000001','40000000-0000-4000-8000-000000000001','products','50000000-0000-4000-8000-000000000005'),
 'Staff has no task assignment for the unassigned product');

-- Founder: organization-wide access and team/department control.
reset role;
set local role authenticated;
select set_config('request.jwt.claim.sub','10000000-0000-4000-8000-000000000001',true);
select set_config('request.jwt.claims','{"sub":"10000000-0000-4000-8000-000000000001","role":"authenticated"}',true);
select is((select count(*)::int from public.products),3,'Founder sees products across all departments');
select is((select count(*)::int from public.products where org_id='20000000-0000-4000-8000-000000000002'),0,'Founder membership cannot cross into another organization');
select is((select count(*)::int from public.enquiries),2,'Founder sees enquiries across all departments');
select is((select count(*)::int from public.support_tickets),2,'Founder sees support tickets across all departments');
select is((select count(*)::int from public.content_pages),2,'Founder sees content across all departments');
select is((select count(*)::int from public.org_memberships),3,'Founder sees all organization memberships');
select ok(private.has_org_permission('20000000-0000-4000-8000-000000000001','team.manage'),'Founder has team management permission');
select throws_ok($q$delete from public.org_memberships where id='30000000-0000-4000-8000-000000000001'$q$,'P0001','An organization must retain at least one active Founder','Founder cannot remove the last active Founder');
select lives_ok($$insert into public.org_departments(org_id,name) values ('20000000-0000-4000-8000-000000000001','Founder created')$$,'Founder can create a department');

select * from finish();
rollback;
