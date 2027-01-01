-- UP-16b: the tutor answers a booking request.

create function public.respond_to_booking(
  p_booking_id       uuid,
  p_accept           boolean,
  p_meeting_link     text default null,
  p_meeting_location text default null,
  p_reason           text default null
)
returns public.booking_status
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_tutor   uuid := auth.uid();
  b         public.bookings%rowtype;
  v_minutes int;
  v_link    text := nullif(btrim(p_meeting_link), '');
  v_place   text := nullif(btrim(p_meeting_location), '');
begin
  if v_tutor is null then raise exception 'not_logged_in'; end if;
  if (select public.my_role()) is distinct from 'tutor' then raise exception 'not_a_tutor'; end if;
  if p_accept is null then raise exception 'decision_required'; end if;

  -- lock the row so two answers cannot run at the same moment
  select * into b from public.bookings where id = p_booking_id and tutor_id = v_tutor for update;
  if not found then raise exception 'booking_not_found'; end if;

  if b.status <> 'requested' then raise exception 'invalid_status'; end if;
  if b.respond_by is null or now() > b.respond_by then raise exception 'response_deadline_passed'; end if;

  if not p_accept then
    update public.bookings
       set status = 'rejected',
           cancellation_reason = nullif(btrim(p_reason), '')
     where id = b.id;

    insert into public.notifications (user_id, type, title, body, data)
    values (b.student_id, 'booking_rejected', 'Lesson request declined',
            'The tutor could not take this lesson. You can request another time or tutor.',
            jsonb_build_object('booking_id', b.id));
    return 'rejected';
  end if;

  -- accepting: the student must be told HOW to meet
  if b.format = 'online' then
    if v_link is null then raise exception 'meeting_details_required'; end if;
    if v_link !~* '^https?://[^[:space:]]+$' then raise exception 'invalid_meeting_link'; end if;
  else
    if v_place is null then raise exception 'meeting_details_required'; end if;
  end if;

  -- friendly pre-check; the database constraint below is the final guard
  if exists (select 1 from public.bookings o
             where o.tutor_id = b.tutor_id and o.id <> b.id
               and o.status in ('accepted', 'confirmed')
               and tstzrange(o.start_at, o.end_at) && tstzrange(b.start_at, b.end_at)) then
    raise exception 'slot_taken';
  end if;

  select payment_deadline_minutes into v_minutes from public.platform_settings;

  begin
    update public.bookings
       set status = 'accepted',
           accepted_at = now(),
           pay_by = now() + v_minutes * interval '1 minute',
           meeting_link = case when b.format = 'online' then v_link else null end,
           meeting_location = case when b.format = 'in_person' then v_place else null end
     where id = b.id;
  exception when exclusion_violation then
    raise exception 'slot_taken';
  end;

  insert into public.notifications (user_id, type, title, body, data)
  values (b.student_id, 'booking_accepted', 'Lesson request accepted',
          'Your tutor accepted. Please pay before the deadline to confirm the lesson.',
          jsonb_build_object('booking_id', b.id));

  return 'accepted';
end;
$$;

revoke all on function public.respond_to_booking(uuid, boolean, text, text, text) from public;
grant execute on function public.respond_to_booking(uuid, boolean, text, text, text) to authenticated;