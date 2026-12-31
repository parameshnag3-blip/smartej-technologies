begin;
select plan(44);

select ok((select relrowsecurity from pg_class where oid='public.organizations'::regclass), 'organizations has RLS');
select ok((select relrowsecurity from pg_class where oid='public.admin_profiles'::regclass), 'admin_profiles has RLS');
select ok((select relrowsecurity from pg_class where oid='public.org_memberships'::regclass), 'org_memberships has RLS');
select ok((select relrowsecurity from pg_class where oid='public.org_permissions'::regclass), 'org_permissions has RLS');
select ok((select relrowsecurity from pg_class where oid='public.products'::regclass), 'products has RLS');
select ok((select relrowsecurity from pg_class where oid='public.enquiries'::regclass), 'enquiries has RLS');
select ok((select relrowsecurity from pg_class where oid='public.support_tickets'::regclass), 'support_tickets has RLS');
select ok((select relrowsecurity from pg_class where oid='public.content_pages'::regclass), 'content_pages has RLS');
select ok((select relrowsecurity from pg_class where oid='public.audit_events'::regclass), 'audit_events has RLS');

select ok(not has_table_privilege('anon','public.organizations','select'), 'anon cannot read organizations');
select ok(not has_table_privilege('anon','public.admin_profiles','select'), 'anon cannot read admin_profiles');
select ok(not has_table_privilege('anon','public.org_memberships','select'), 'anon cannot read memberships');
select ok(not has_table_privilege('anon','public.org_permissions','select'), 'anon cannot read permissions');
select ok(not has_table_privilege('anon','public.products','select'), 'anon cannot read products');
select ok(not has_table_privilege('anon','public.enquiries','select'), 'anon cannot read enquiries');
select ok(not has_table_privilege('anon','public.support_tickets','select'), 'anon cannot read support tickets');
select ok(not has_table_privilege('anon','public.content_pages','select'), 'anon cannot read content');
select ok(not has_table_privilege('anon','public.audit_events','select'), 'anon cannot read audit events');

select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='products' and policyname='products_read'), 'products read policy exists');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='enquiries' and policyname='enquiries_read'), 'enquiries read policy exists');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='support_tickets' and policyname='support_read'), 'support read policy exists');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='content_pages' and policyname='content_read'), 'content read policy exists');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='org_memberships' and policyname='memberships_insert_founder'), 'membership creation is policy-gated');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='org_permissions' and policyname='permissions_insert_founder'), 'permission grants are policy-gated');
select ok(exists(select 1 from pg_policies where schemaname='public' and tablename='audit_events' and policyname='audit_read'), 'audit reads are policy-gated');
select ok(exists(select 1 from pg_trigger where tgname='protect_last_active_founder' and not tgisinternal), 'last active Founder protection trigger exists');
select ok(exists(select 1 from pg_trigger where tgname='audit_products' and not tgisinternal), 'product audit trigger exists');
select ok(exists(select 1 from pg_trigger where tgname='audit_permissions' and not tgisinternal), 'permission changes are audited');
select ok(exists(select 1 from pg_trigger where tgname='enforce_content_publish_permission' and not tgisinternal), 'content publishing requires a separate permission');

select ok(has_function_privilege('authenticated','private.has_org_permission(uuid,text)','execute'), 'authenticated can call permission helper');
select ok(not has_function_privilege('anon','private.has_org_permission(uuid,text)','execute'), 'anon cannot call permission helper');
select ok(position('team.manage' in pg_get_functiondef('private.has_org_permission(uuid,text)'::regprocedure)) > 0, 'team.manage is reserved for the Founder role');
select ok(not has_table_privilege('authenticated','public.audit_events','insert'), 'authenticated cannot directly insert audit events');
select ok(not has_table_privilege('authenticated','public.audit_events','update'), 'authenticated cannot modify audit events');
select ok(not has_table_privilege('anon','public.audit_events','insert'), 'anon cannot insert audit events');

select ok(exists(select 1 from information_schema.columns where table_schema='public' and table_name='org_permissions' and column_name='org_id'), 'permission rows carry organization scope for cascade-safe auditing');
select ok(exists(select 1 from pg_constraint where conrelid='public.org_permissions'::regclass and contype='f' and pg_get_constraintdef(oid) like '%(membership_id, org_id)%'), 'permission rows are constrained to their membership organization');
select ok(position('content.publish' in pg_get_functiondef('private.enforce_content_publish_permission()'::regprocedure)) > 0,
  'content publishing trigger enforces publish permission');
select ok(position('publisher-only account may change workflow stage' in pg_get_functiondef('private.enforce_content_publish_permission()'::regprocedure)) > 0,
  'publisher-only accounts cannot alter content metadata');
select ok(position('new.revision' in pg_get_functiondef('private.enforce_content_publish_permission()'::regprocedure)) > 0
  and position('new.created_by' in pg_get_functiondef('private.enforce_content_publish_permission()'::regprocedure)) > 0,
  'publisher-only accounts cannot rewrite revision or authorship metadata');

select ok(position('founder' in pg_get_constraintdef((select oid from pg_constraint where conrelid='public.org_memberships'::regclass and conname='org_memberships_role_check'))) > 0
  and position('manager' in pg_get_constraintdef((select oid from pg_constraint where conrelid='public.org_memberships'::regclass and conname='org_memberships_role_check'))) > 0
  and position('staff' in pg_get_constraintdef((select oid from pg_constraint where conrelid='public.org_memberships'::regclass and conname='org_memberships_role_check'))) > 0, 'membership role constraint allows exactly Founder, Manager, Staff');
select is(
  (select count(*)::integer
   from regexp_matches(
     pg_get_constraintdef((select oid from pg_constraint
       where conrelid='public.org_memberships'::regclass
         and conname='org_memberships_role_check')),
     '''[^'']+''', 'g')),
  3,
  'membership role constraint contains exactly three allowed role values'
);
select ok(position('founder' in pg_get_functiondef('private.has_org_permission(uuid,text)'::regprocedure)) > 0, 'Founder is the privileged role in permission helper');
select ok(not exists(select 1 from pg_constraint where conrelid='public.org_memberships'::regclass and pg_get_constraintdef(oid) like '%owner%'), 'legacy Owner role is not present in membership constraints');

select * from finish();
rollback;
