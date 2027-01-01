-- UP-07 part 2b: notifications and reviews

-- ---------- notifications ----------
-- Users read their own notifications and may change ONLY read_at (mark as read).
-- Nobody creates notifications from the app: our database functions do.
revoke all on public.notifications from anon, authenticated;
grant select on public.notifications to authenticated;
grant update (read_at) on public.notifications to authenticated;

create policy notifications_select_own on public.notifications
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy notifications_update_own on public.notifications
  for update to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- ---------- reviews ----------
-- Direct reads: the student who wrote it, the tutor it is about, admins.
-- Everyone else reads reviews through list_tutor_reviews() below. No writes from the app.
revoke all on public.reviews from anon, authenticated;
grant select on public.reviews to authenticated;

create policy reviews_select_parties_or_admin on public.reviews
  for select to authenticated
  using (
    student_id = (select auth.uid())
    or tutor_id = (select auth.uid())
    or (select public.is_admin())
  );

-- The public list of a tutor's reviews: rating, comment, date and the reviewer's FIRST NAME only.
create function public.list_tutor_reviews(p_tutor_id uuid, p_limit int default 20, p_offset int default 0)
returns table (id uuid, rating smallint, comment text, created_at timestamptz, reviewer_name text)
language sql
stable
security definer
set search_path = ''
as $$
  select r.id, r.rating, r.comment, r.created_at,
         coalesce(nullif(split_part(p.full_name, ' ', 1), ''), 'Student')
  from public.reviews r
  join public.profiles p on p.id = r.student_id
  where r.tutor_id = p_tutor_id
    and (select public.is_tutor_approved(p_tutor_id))
  order by r.created_at desc
  limit least(greatest(coalesce(p_limit, 20), 1), 50)
  offset greatest(coalesce(p_offset, 0), 0);
$$;

revoke all on function public.list_tutor_reviews(uuid, int, int) from public, anon;
grant execute on function public.list_tutor_reviews(uuid, int, int) to authenticated;

-- A student reviews a lesson that was completed. One review per lesson.
-- It takes the BOOKING id, because students can read their bookings but not the sessions table.
create function public.submit_review(p_booking_id uuid, p_rating smallint, p_comment text default null)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid     uuid := auth.uid();
  v_comment text := nullif(btrim(p_comment), '');
  b         public.bookings%rowtype;
  s         public.sessions%rowtype;
  v_id      uuid;
begin
  if v_uid is null then raise exception 'not_logged_in'; end if;
  if (select public.my_role()) is distinct from 'student' then raise exception 'not_a_student'; end if;
  if p_rating is null or p_rating < 1 or p_rating > 5 then raise exception 'invalid_rating'; end if;
  if v_comment is not null and char_length(v_comment) > 1000 then raise exception 'comment_too_long'; end if;

  -- the booking must be THIS student's
  select * into b from public.bookings where id = p_booking_id and student_id = v_uid;
  if not found then raise exception 'booking_not_found'; end if;

  select * into s from public.sessions where booking_id = b.id;
  if not found or s.status <> 'completed' or b.status <> 'completed' then raise exception 'lesson_not_completed'; end if;

  if exists (select 1 from public.reviews where session_id = s.id) then raise exception 'already_reviewed'; end if;

  -- lock the tutor row so two reviews at the same moment cannot store a stale average
  perform 1 from public.tutor_profiles where user_id = b.tutor_id for update;

  begin
    insert into public.reviews (session_id, student_id, tutor_id, rating, comment)
    values (s.id, v_uid, b.tutor_id, p_rating, v_comment)
    returning id into v_id;
  exception when unique_violation then
    raise exception 'already_reviewed';
  end;

  update public.tutor_profiles tp
     set rating_avg = agg.a, rating_count = agg.c
    from (select round(avg(rating)::numeric, 2) as a, count(*)::int as c
            from public.reviews where tutor_id = b.tutor_id) agg
   where tp.user_id = b.tutor_id;

  insert into public.notifications (user_id, type, title, body, data)
  values (b.tutor_id, 'review_received', 'New review',
          'A student reviewed your lesson.',
          jsonb_build_object('booking_id', b.id, 'review_id', v_id));
  return v_id;
end;
$$;

revoke all on function public.submit_review(uuid, smallint, text) from public, anon;
grant execute on function public.submit_review(uuid, smallint, text) to authenticated;