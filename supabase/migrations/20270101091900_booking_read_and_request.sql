-- UP-16a: read access to bookings, counterpart names, and create_booking_request().

-- One place that says which time zone tutors' weekly hours are written in.
create function public.platform_tz()
returns text
language sql
immutable
as $$ select 'Africa/Addis_Ababa'::text $$;

-- ---------- bookings: read only, never written directly ----------
revoke all on public.bookings from anon, authenticated;
grant select on public.bookings to authenticated;

create policy bookings_select_participants on public.bookings
  for select to authenticated
  using (
    student_id = (select auth.uid())
    or tutor_id = (select auth.uid())
    or (select public.is_admin())
  );

-- A student and tutor who share a booking may see each other's profile row (name, photo).
create policy profiles_select_booking_counterpart on public.profiles
  for select to authenticated
  using (
    exists (
      select 1 from public.bookings b
      where (b.student_id = (select auth.uid()) and b.tutor_id = profiles.id)
         or (b.tutor_id = (select auth.uid()) and b.student_id = profiles.id)
    )
  );

-- ---------- create_booking_request ----------
create function public.create_booking_request(
  p_tutor_id         uuid,
  p_level_id         uuid,
  p_format           public.lesson_format,
  p_start_at         timestamptz,
  p_duration_minutes smallint,
  p_student_note     text default null
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_student   uuid := auth.uid();
  v_rate      numeric;
  v_method    public.teaching_method;
  v_end_at    timestamptz;
  v_tz        text := public.platform_tz();
  v_local_s   timestamp;
  v_local_e   timestamp;
  v_hours     int;
  v_respond   timestamptz;
  v_id        uuid;
begin
  if v_student is null then raise exception 'not_logged_in'; end if;
  if (select public.my_role()) is distinct from 'student' then raise exception 'not_a_student'; end if;

  if p_duration_minutes is null or p_duration_minutes < 60 or p_duration_minutes > 240
     or p_duration_minutes % 30 <> 0 then
    raise exception 'invalid_duration';
  end if;

  if p_start_at is null or p_start_at <= now() then raise exception 'start_in_past'; end if;
  v_end_at := p_start_at + p_duration_minutes * interval '1 minute';

  -- tutor must be approved, active, priced
  select tp.hourly_rate_etb, tp.teaching_method
    into v_rate, v_method
  from public.tutor_profiles tp
  join public.profiles p on p.id = tp.user_id
  where tp.user_id = p_tutor_id
    and tp.application_status = 'approved'
    and tp.hourly_rate_etb is not null
    and p.role = 'tutor'
    and p.account_status = 'active';
  if not found then raise exception 'tutor_unavailable'; end if;

  if not exists (select 1 from public.tutor_subjects ts
                 where ts.tutor_id = p_tutor_id and ts.level_id = p_level_id) then
    raise exception 'level_not_offered';
  end if;

  if v_method is null or v_method::text not in ('both', p_format::text) then
    raise exception 'format_not_offered';
  end if;

  -- must fit inside ONE weekly availability rule, on one calendar day, in platform time
  v_local_s := p_start_at at time zone v_tz;
  v_local_e := v_end_at  at time zone v_tz;
  if v_local_s::date <> v_local_e::date
     or not exists (
       select 1 from public.availability_rules ar
       where ar.tutor_id = p_tutor_id
         and ar.day_of_week = extract(isodow from v_local_s)::int
         and ar.start_time <= v_local_s::time
         and ar.end_time   >= v_local_e::time
     ) then
    raise exception 'outside_weekly_hours';
  end if;

  -- only ACCEPTED or CONFIRMED lessons block a slot; pending requests do not
  if exists (select 1 from public.bookings b
             where b.tutor_id = p_tutor_id
               and b.status in ('accepted', 'confirmed')
               and tstzrange(b.start_at, b.end_at) && tstzrange(p_start_at, v_end_at)) then
    raise exception 'slot_taken';
  end if;

  select tutor_response_hours into v_hours from public.platform_settings;
  v_respond := least(now() + v_hours * interval '1 hour', p_start_at);

  insert into public.bookings (
    student_id, tutor_id, level_id, format, start_at, end_at,
    duration_minutes, price_etb, student_note, respond_by
  ) values (
    v_student, p_tutor_id, p_level_id, p_format, p_start_at, v_end_at,
    p_duration_minutes, round(v_rate * p_duration_minutes / 60, 2), p_student_note, v_respond
  )
  returning id into v_id;

  insert into public.notifications (user_id, type, title, body, data)
  values (p_tutor_id, 'booking_requested', 'New lesson request',
          'A student requested a lesson. Please respond before the deadline.',
          jsonb_build_object('booking_id', v_id));

  return v_id;
end;
$$;

revoke all on function public.create_booking_request(uuid, uuid, public.lesson_format, timestamptz, smallint, text) from public;
grant execute on function public.create_booking_request(uuid, uuid, public.lesson_format, timestamptz, smallint, text) to authenticated;