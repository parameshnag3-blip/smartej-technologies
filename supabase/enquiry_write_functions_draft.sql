-- SMARTEJ TECHNOLOGIES — Trusted enquiry write function draft
-- DESIGN / REVIEW DRAFT ONLY. Do not apply to a live database.
-- Apply only after poc_schema_design.sql in a disposable PostgreSQL/Supabase project.
-- Keep schema "private" excluded from PostgREST exposed schemas.
-- Functions are not a browser-facing API; invoke only from a trusted server layer.
-- Review SECURITY DEFINER ownership and effective privileges before any execution.

create or replace function private.add_enquiry_note(
  target_enquiry uuid,
  note_text text
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor_id uuid := auth.uid();
  actor_role public.admin_role;
  enquiry_row public.enquiries%rowtype;
  created_note_id uuid;
begin
  if actor_id is null then
    raise exception using errcode = '28000', message = 'authentication_required';
  end if;

  if note_text is null or char_length(btrim(note_text)) not between 1 and 3000 then
    raise exception using errcode = '22023', message = 'invalid_note';
  end if;

  select p.role into actor_role
  from public.profiles p
  where p.user_id = actor_id and p.active = true;

  if actor_role is null then
    raise exception using errcode = '42501', message = 'forbidden';
  end if;

  select e.* into enquiry_row
  from public.enquiries e
  where e.id = target_enquiry
  for update;

  if not found or not private.can_access_enquiry(enquiry_row.team_id, enquiry_row.assigned_to) then
    raise exception using errcode = 'P0002', message = 'not_found_or_out_of_scope';
  end if;

  insert into public.enquiry_notes (enquiry_id, author_user_id, note)
  values (enquiry_row.id, actor_id, btrim(note_text))
  returning id into created_note_id;

  insert into public.audit_events
    (actor_user_id, event_type, entity_type, entity_id, metadata)
  values
    (actor_id, 'enquiry.note_added', 'enquiry', enquiry_row.id,
     jsonb_build_object('note_id', created_note_id));

  return created_note_id;
end;
$$;

create or replace function private.transition_enquiry_status(
  target_enquiry uuid,
  new_status public.enquiry_status,
  transition_reason text,
  expected_version integer
)
returns integer
language plpgsql
security definer
set search_path = ''
as $$
declare
  actor_id uuid := auth.uid();
  actor_role public.admin_role;
  enquiry_row public.enquiries%rowtype;
  reason_value text := nullif(btrim(transition_reason), '');
  next_version integer;
  allowed_transition boolean := false;
begin
  if actor_id is null then
    raise exception using errcode = '28000', message = 'authentication_required';
  end if;

  if expected_version is null or expected_version < 1 then
    raise exception using errcode = '22023', message = 'invalid_expected_version';
  end if;

  select p.role into actor_role
  from public.profiles p
  where p.user_id = actor_id and p.active = true;

  if actor_role is null then
    raise exception using errcode = '42501', message = 'forbidden';
  end if;

  select e.* into enquiry_row
  from public.enquiries e
  where e.id = target_enquiry
  for update;

  if not found or not private.can_access_enquiry(enquiry_row.team_id, enquiry_row.assigned_to) then
    raise exception using errcode = 'P0002', message = 'not_found_or_out_of_scope';
  end if;

  if enquiry_row.version <> expected_version then
    raise exception using errcode = '40001', message = 'stale_version';
  end if;

  if enquiry_row.status = 'resolved' and new_status = 'open' then
    allowed_transition := actor_role in ('founder_admin', 'operations_admin')
      and reason_value is not null;
  elsif new_status = 'resolved' then
    allowed_transition := enquiry_row.status = 'in_progress'
      and reason_value is not null;
  else
    allowed_transition :=
      (enquiry_row.status = 'new' and new_status = 'open')
      or (enquiry_row.status = 'open' and new_status = 'in_progress')
      or (enquiry_row.status = 'in_progress' and new_status = 'waiting_submitter')
      or (enquiry_row.status = 'waiting_submitter' and new_status = 'in_progress');
  end if;

  if not allowed_transition then
    raise exception using errcode = '22023', message = 'invalid_transition';
  end if;

  update public.enquiries
  set status = new_status,
      resolution_reason = case
        when new_status = 'resolved' then reason_value
        when enquiry_row.status = 'resolved' and new_status = 'open' then null
        else resolution_reason
      end,
      version = version + 1
  where id = enquiry_row.id
  returning version into next_version;

  insert into public.audit_events
    (actor_user_id, event_type, entity_type, entity_id, metadata)
  values
    (actor_id, case
       when enquiry_row.status = 'resolved' and new_status = 'open'
         then 'enquiry.reopened'
       when new_status = 'resolved'
         then 'enquiry.resolved'
       else 'enquiry.status_changed'
     end,
     'enquiry', enquiry_row.id,
     jsonb_build_object(
       'from_status', enquiry_row.status,
       'to_status', new_status,
       'from_version', enquiry_row.version,
       'to_version', next_version,
       'reason', reason_value
     ));

  return next_version;
end;
$$;

-- Database permission only. This does not make these functions reachable over
-- PostgREST while the private schema is correctly excluded from exposed schemas.
revoke all on function private.add_enquiry_note(uuid, text) from public, anon, authenticated;
revoke all on function private.transition_enquiry_status(uuid, public.enquiry_status, text, integer)
  from public, anon, authenticated;
grant execute on function private.add_enquiry_note(uuid, text) to authenticated;
grant execute on function private.transition_enquiry_status(uuid, public.enquiry_status, text, integer)
  to authenticated;

-- Do not add direct table write grants. Do not expose private via PostgREST.
-- Before approval, add automated tests for role boundaries, invalid transitions,
-- stale versions, rollback/audit atomicity, concurrency, and API non-exposure.
