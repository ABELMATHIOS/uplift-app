-- UP-07 part 2c: conversations and messages

-- Helper: is the caller one of the two people in this conversation?
-- (security definer so the messages policy does not have to read conversations through RLS again)
create function public.is_conversation_member(p_conversation_id uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.conversations c
    where c.id = p_conversation_id
      and (c.student_id = (select auth.uid()) or c.tutor_id = (select auth.uid()))
  )
$$;
revoke all on function public.is_conversation_member(uuid) from public, anon;
grant execute on function public.is_conversation_member(uuid) to authenticated;

-- Read-only from the app. Every write goes through the functions below.
revoke all on public.conversations, public.messages from anon, authenticated;
grant select on public.conversations, public.messages to authenticated;

create policy conversations_select_members_or_admin on public.conversations
  for select to authenticated
  using (
    student_id = (select auth.uid())
    or tutor_id = (select auth.uid())
    or (select public.is_admin())
  );

create policy messages_select_members_or_admin on public.messages
  for select to authenticated
  using (
    (select public.is_conversation_member(conversation_id))
    or (select public.is_admin())
  );

-- ---------- start_conversation ----------
-- Opens (or returns) the conversation between a student and a tutor.
-- Only allowed once a booking exists between them, in any status.
create function public.start_conversation(p_other_id uuid)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid  uuid := auth.uid();
  v_role text;
  v_s    uuid;
  v_t    uuid;
  v_id   uuid;
begin
  if v_uid is null then raise exception 'not_logged_in'; end if;
  v_role := (select public.my_role());
  if v_role is null or v_role not in ('student', 'tutor') then raise exception 'not_a_participant'; end if;

  if v_role = 'student' then v_s := v_uid; v_t := p_other_id; else v_s := p_other_id; v_t := v_uid; end if;

  -- one message for every refusal, so nobody can probe who exists or who has booked whom
  if v_s is null or v_t is null or v_s = v_t
     or not exists (select 1 from public.bookings where student_id = v_s and tutor_id = v_t) then
    raise exception 'chat_not_allowed';
  end if;

  insert into public.conversations (student_id, tutor_id) values (v_s, v_t)
  on conflict (student_id, tutor_id) do nothing;

  select id into v_id from public.conversations where student_id = v_s and tutor_id = v_t;
  return v_id;
end;
$$;
revoke all on function public.start_conversation(uuid) from public, anon;
grant execute on function public.start_conversation(uuid) to authenticated;

-- ---------- send_message ----------
create function public.send_message(p_conversation_id uuid, p_body text)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid   uuid := auth.uid();
  v_body  text := nullif(btrim(p_body), '');
  c       public.conversations%rowtype;
  v_other uuid;
  v_id    uuid;
begin
  if v_uid is null then raise exception 'not_logged_in'; end if;
  if (select public.my_role()) is null or (select public.my_role()) not in ('student', 'tutor') then raise exception 'not_a_participant'; end if;
  if v_body is null or char_length(v_body) > 2000 then raise exception 'invalid_body'; end if;

  select * into c from public.conversations
   where id = p_conversation_id and (student_id = v_uid or tutor_id = v_uid);
  if not found then raise exception 'conversation_not_found'; end if;

  v_other := case when c.student_id = v_uid then c.tutor_id else c.student_id end;

  insert into public.messages (conversation_id, sender_id, body) values (c.id, v_uid, v_body)
  returning id into v_id;
  update public.conversations set last_message_at = now() where id = c.id;

  -- one unread "new message" notice per conversation, not one per message
  if not exists (
    select 1 from public.notifications
     where user_id = v_other and type = 'new_message' and read_at is null
       and data->>'conversation_id' = c.id::text
  ) then
    insert into public.notifications (user_id, type, title, body, data)
    values (v_other, 'new_message', 'New message', 'You have a new message.',
            jsonb_build_object('conversation_id', c.id));
  end if;
  return v_id;
end;
$$;
revoke all on function public.send_message(uuid, text) from public, anon;
grant execute on function public.send_message(uuid, text) to authenticated;

-- ---------- mark_messages_read ----------
-- Marks the OTHER person's unread messages as read. Returns how many.
create function public.mark_messages_read(p_conversation_id uuid)
returns int
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_n   int;
begin
  if v_uid is null then raise exception 'not_logged_in'; end if;
  if not exists (
    select 1 from public.conversations
     where id = p_conversation_id and (student_id = v_uid or tutor_id = v_uid)
  ) then raise exception 'conversation_not_found'; end if;

  update public.messages set read_at = now()
   where conversation_id = p_conversation_id and sender_id <> v_uid and read_at is null;
  get diagnostics v_n = row_count;

  update public.notifications set read_at = now()
   where user_id = v_uid and type = 'new_message' and read_at is null
     and data->>'conversation_id' = p_conversation_id::text;
  return v_n;
end;
$$;
revoke all on function public.mark_messages_read(uuid) from public, anon;
grant execute on function public.mark_messages_read(uuid) to authenticated;

-- ---------- live updates ----------
-- Lets the chat screen receive new messages instantly. Realtime still obeys the select policy above.
do $$
begin
  if exists (select 1 from pg_publication where pubname = 'supabase_realtime')
     and not exists (select 1 from pg_publication_tables
                      where pubname = 'supabase_realtime' and schemaname = 'public' and tablename = 'messages') then
    alter publication supabase_realtime add table public.messages;
  end if;
end $$;