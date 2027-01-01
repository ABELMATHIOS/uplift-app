-- UP-16d: both sides confirm the lesson happened. When both have, the booking is completed.

create function public.confirm_session_completion(p_booking_id uuid)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid   uuid := auth.uid();
  b       public.bookings%rowtype;
  s       public.sessions%rowtype;
  v_is_student boolean;
  v_other uuid;
begin
  if v_uid is null then raise exception 'not_logged_in'; end if;
  if (select public.my_role()) not in ('student', 'tutor') then raise exception 'not_a_participant'; end if;

  -- lock the booking so two simultaneous confirmations cannot both think they are "first"
  select * into b from public.bookings
   where id = p_booking_id and (student_id = v_uid or tutor_id = v_uid)
   for update;
  if not found then raise exception 'booking_not_found'; end if;

  if b.status <> 'confirmed' then raise exception 'invalid_status'; end if;
  if b.start_at > now() then raise exception 'lesson_not_started'; end if;
  if b.needs_admin_review then raise exception 'under_review'; end if;

  select * into s from public.sessions where booking_id = b.id for update;
  if not found then raise exception 'session_not_found'; end if;
  if s.status <> 'scheduled' then raise exception 'under_review'; end if;

  v_is_student := (b.student_id = v_uid);
  v_other := case when v_is_student then b.tutor_id else b.student_id end;

  if (v_is_student and s.student_confirmed_at is not null)
     or (not v_is_student and s.tutor_confirmed_at is not null) then
    raise exception 'already_confirmed';
  end if;

  if v_is_student then
    update public.sessions set student_confirmed_at = now(), updated_at = now() where id = s.id
    returning * into s;
  else
    update public.sessions set tutor_confirmed_at = now(), updated_at = now() where id = s.id
    returning * into s;
  end if;

  if s.student_confirmed_at is not null and s.tutor_confirmed_at is not null then
    update public.sessions set status = 'completed', completed_at = now(), updated_at = now() where id = s.id;
    update public.bookings set status = 'completed' where id = b.id;

    insert into public.notifications (user_id, type, title, body, data)
    values
      (b.student_id, 'session_completed', 'Lesson completed', 'Both of you confirmed the lesson. Thank you!', jsonb_build_object('booking_id', b.id)),
      (b.tutor_id,   'session_completed', 'Lesson completed', 'Both of you confirmed the lesson.',            jsonb_build_object('booking_id', b.id));
    return 'completed';
  end if;

  insert into public.notifications (user_id, type, title, body, data)
  values (v_other, 'session_confirmation_needed', 'Please confirm the lesson',
          'The other person confirmed the lesson took place. Please confirm it too.',
          jsonb_build_object('booking_id', b.id));
  return 'waiting_for_other';
end;
$$;

revoke all on function public.confirm_session_completion(uuid) from public;
grant execute on function public.confirm_session_completion(uuid) to authenticated;