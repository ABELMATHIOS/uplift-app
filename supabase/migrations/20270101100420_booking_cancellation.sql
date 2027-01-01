-- UP-16c: cancellation rules. Three functions the app calls, one internal helper.

-- Internal helper: what WOULD happen if this person cancelled this booking now?
-- Not granted to the app. Both the preview and the real cancel use it, so they can never disagree.
create function public._cancellation_outcome(b public.bookings, p_actor text)
returns text
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_window int;
begin
  if b.status not in ('requested', 'accepted', 'confirmed') then return 'invalid_status'; end if;
  if b.start_at <= now() then return 'lesson_started'; end if;

  if p_actor = 'student' then
    if b.status = 'requested' then return 'withdraw'; end if;
    if b.status = 'accepted'  then return 'free_cancel'; end if;
    -- confirmed (paid)
    if b.needs_admin_review then return 'already_under_review'; end if;
    select refund_window_hours into v_window from public.platform_settings;
    -- "more than" the window: exactly 48 h is NOT more than 48 h
    if b.start_at - now() > v_window * interval '1 hour' then return 'refund_requested'; end if;
    return 'admin_review';
  end if;

  -- tutor
  if b.status = 'requested' then return 'use_reject'; end if;
  if b.status = 'accepted'  then return 'free_cancel'; end if;
  if b.needs_admin_review then return 'already_under_review'; end if;
  return 'tutor_request';
end;
$$;

revoke all on function public._cancellation_outcome(public.bookings, text) from public;

-- ---------- cancellation_preview: read only, used by the cancel screen ----------
create function public.cancellation_preview(p_booking_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid    uuid := auth.uid();
  b        public.bookings%rowtype;
  v_actor  text;
  v_out    text;
  v_window int;
  v_amount numeric;
begin
  if v_uid is null then raise exception 'not_logged_in'; end if;
  if (select public.my_role()) not in ('student', 'tutor') then raise exception 'not_a_participant'; end if;

  select * into b from public.bookings
   where id = p_booking_id and (student_id = v_uid or tutor_id = v_uid);
  if not found then raise exception 'booking_not_found'; end if;

  v_actor := case when b.student_id = v_uid then 'student' else 'tutor' end;
  v_out := public._cancellation_outcome(b, v_actor);
  select refund_window_hours into v_window from public.platform_settings;

  if v_out = 'refund_requested' then
    select amount_etb into v_amount from public.payments where booking_id = b.id and status = 'paid';
  end if;

  return jsonb_build_object(
    'outcome', v_out,
    'action', case
      when v_out in ('withdraw', 'free_cancel', 'refund_requested', 'admin_review') then 'cancel_booking'
      when v_out = 'tutor_request' then 'request_tutor_cancellation'
      when v_out = 'use_reject' then 'respond_to_booking'
      else null end,
    'hours_before_start', round(extract(epoch from (b.start_at - now())) / 3600, 2),
    'refund_window_hours', v_window,
    'refund_amount_etb', v_amount
  );
end;
$$;

revoke all on function public.cancellation_preview(uuid) from public;
grant execute on function public.cancellation_preview(uuid) to authenticated;

-- ---------- cancel_booking ----------
create function public.cancel_booking(p_booking_id uuid, p_reason text default null)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid     uuid := auth.uid();
  b         public.bookings%rowtype;
  v_actor   text;
  v_out     text;
  v_reason  text := nullif(btrim(p_reason), '');
  v_pay     public.payments%rowtype;
  v_other   uuid;
  v_status  public.booking_status;
begin
  if v_uid is null then raise exception 'not_logged_in'; end if;
  if (select public.my_role()) not in ('student', 'tutor') then raise exception 'not_a_participant'; end if;

  select * into b from public.bookings
   where id = p_booking_id and (student_id = v_uid or tutor_id = v_uid)
   for update;
  if not found then raise exception 'booking_not_found'; end if;

  v_actor := case when b.student_id = v_uid then 'student' else 'tutor' end;
  v_out := public._cancellation_outcome(b, v_actor);

  if v_out in ('invalid_status', 'lesson_started', 'already_under_review') then raise exception '%', v_out; end if;
  if v_out = 'tutor_request' then raise exception 'use_tutor_cancellation_request'; end if;
  if v_out = 'use_reject' then raise exception 'use_respond_to_booking'; end if;

  v_other  := case when v_actor = 'student' then b.tutor_id else b.student_id end;
  v_status := case when v_actor = 'student' then 'cancelled_by_student' else 'cancelled_by_tutor' end;

  if v_out in ('withdraw', 'free_cancel', 'refund_requested') then
    update public.bookings
       set status = v_status, cancelled_at = now(), cancellation_reason = v_reason
     where id = b.id;

    if v_out = 'refund_requested' then
      select * into v_pay from public.payments where booking_id = b.id and status = 'paid';
      if not found then raise exception 'payment_not_found'; end if;
      begin
        insert into public.refunds (payment_id, booking_id, requested_by, reason, amount_etb, decision, processing)
        values (v_pay.id, b.id, v_uid, v_reason, v_pay.amount_etb, 'requested', 'pending');
      exception when unique_violation then
        raise exception 'refund_already_requested';
      end;
      update public.sessions set status = 'cancelled' where booking_id = b.id;

      insert into public.notifications (user_id, type, title, body, data)
      select p.id, 'refund_requested', 'Refund requested',
             'A student cancelled a paid lesson more than the refund window before the start. Please review the refund.',
             jsonb_build_object('booking_id', b.id)
      from public.profiles p where p.role = 'admin' and p.account_status = 'active';
    end if;

    insert into public.notifications (user_id, type, title, body, data)
    values (v_other, 'booking_cancelled', 'Lesson cancelled',
            'A lesson was cancelled by the ' || v_actor || '.',
            jsonb_build_object('booking_id', b.id));
    return v_out;
  end if;

  -- admin_review: a paid lesson cancelled inside the refund window. Nothing is cancelled automatically.
  update public.bookings
     set needs_admin_review = true, cancellation_reason = v_reason
   where id = b.id;
  update public.sessions set status = 'needs_review' where booking_id = b.id;

  insert into public.notifications (user_id, type, title, body, data)
  select p.id, 'cancellation_review', 'Late cancellation needs review',
         'A student asked to cancel a paid lesson inside the refund window. Please review it.',
         jsonb_build_object('booking_id', b.id)
  from public.profiles p where p.role = 'admin' and p.account_status = 'active';

  insert into public.notifications (user_id, type, title, body, data)
  values (v_other, 'cancellation_under_review', 'Cancellation under review',
          'The student asked to cancel. An admin is reviewing it.',
          jsonb_build_object('booking_id', b.id));
  return v_out;
end;
$$;

revoke all on function public.cancel_booking(uuid, text) from public;
grant execute on function public.cancel_booking(uuid, text) to authenticated;

-- ---------- request_tutor_cancellation ----------
create function public.request_tutor_cancellation(p_booking_id uuid, p_reason text)
returns text
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid    uuid := auth.uid();
  b        public.bookings%rowtype;
  v_reason text := nullif(btrim(p_reason), '');
  v_out    text;
begin
  if v_uid is null then raise exception 'not_logged_in'; end if;
  if (select public.my_role()) is distinct from 'tutor' then raise exception 'not_a_tutor'; end if;
  if v_reason is null then raise exception 'reason_required'; end if;

  select * into b from public.bookings where id = p_booking_id and tutor_id = v_uid for update;
  if not found then raise exception 'booking_not_found'; end if;

  v_out := public._cancellation_outcome(b, 'tutor');
  if v_out in ('invalid_status', 'lesson_started', 'already_under_review') then raise exception '%', v_out; end if;
  if v_out = 'use_reject' then raise exception 'use_respond_to_booking'; end if;
  if v_out = 'free_cancel' then raise exception 'use_cancel_booking'; end if;

  update public.bookings set needs_admin_review = true, cancellation_reason = v_reason where id = b.id;
  update public.sessions set status = 'needs_review' where booking_id = b.id;

  insert into public.notifications (user_id, type, title, body, data)
  select p.id, 'tutor_cancellation_request', 'Tutor asks to cancel a paid lesson',
         'A tutor asked to cancel a paid lesson. Please review it.',
         jsonb_build_object('booking_id', b.id)
  from public.profiles p where p.role = 'admin' and p.account_status = 'active';

  insert into public.notifications (user_id, type, title, body, data)
  values (b.student_id, 'cancellation_under_review', 'Your tutor asked to cancel',
          'Your tutor asked to cancel this lesson. An admin is reviewing it and will contact you.',
          jsonb_build_object('booking_id', b.id));
  return 'tutor_request';
end;
$$;

revoke all on function public.request_tutor_cancellation(uuid, text) from public;
grant execute on function public.request_tutor_cancellation(uuid, text) to authenticated;