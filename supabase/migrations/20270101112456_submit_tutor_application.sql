-- UP-08 backend: a tutor submits (or resubmits) their application.
-- Tutors cannot change application_status themselves (column grants from UP-07), so this function does it.

create function public.submit_tutor_application()
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  t     public.tutor_profiles%rowtype;
  v_docs int;
begin
  if v_uid is null then raise exception 'not_logged_in'; end if;
  if (select public.my_role()) is distinct from 'tutor' then raise exception 'not_a_tutor'; end if;

  select * into t from public.tutor_profiles where user_id = v_uid for update;
  if not found then raise exception 'application_not_found'; end if;

  if t.application_status = 'submitted' then raise exception 'already_submitted'; end if;
  if t.application_status = 'approved'  then raise exception 'already_approved';  end if;
  -- only draft or rejected can be (re)submitted

  if t.hourly_rate_etb is null or t.hourly_rate_etb <= 0
     or t.years_experience is null
     or t.teaching_method is null
     or (t.teaching_method <> 'online' and nullif(btrim(coalesce(t.location, '')), '') is null)
  then
    raise exception 'profile_incomplete';
  end if;

  if not exists (select 1 from public.tutor_subjects where tutor_id = v_uid) then
    raise exception 'levels_required';
  end if;

  select count(distinct type) into v_docs from public.tutor_documents
   where tutor_id = v_uid
     and type in ('degree_certificate', 'teaching_certificate', 'id_document');
  if v_docs < 3 then raise exception 'documents_required'; end if;

  update public.tutor_profiles
     set application_status = 'submitted',
         submitted_at = now(),
         rejection_reason = null,
         updated_at = now()
   where user_id = v_uid;

  insert into public.notifications (user_id, type, title, body, data)
  select p.id, 'application_submitted', 'New tutor application',
         'A tutor submitted an application for review.',
         jsonb_build_object('tutor_id', v_uid)
  from public.profiles p where p.role = 'admin' and p.account_status = 'active';

  return 'submitted';
end;
$$;

revoke all on function public.submit_tutor_application() from public, anon;
grant execute on function public.submit_tutor_application() to authenticated;