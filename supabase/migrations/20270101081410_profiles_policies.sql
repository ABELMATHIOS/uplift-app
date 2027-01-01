-- UP-07 part 1a: helper functions and policies for profiles.

-- Helper: is the caller an active admin?
-- security definer = runs with the owner's rights, so it can read profiles
-- without triggering profiles' own policies (which would loop forever).
create function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid()
      and role = 'admin'
      and account_status = 'active'
  )
$$;

revoke all on function public.is_admin() from public;
grant execute on function public.is_admin() to authenticated;

-- Rows: who can see and change which rows.
create policy profiles_select_own_or_admin on public.profiles
  for select to authenticated
  using (id = (select auth.uid()) or (select public.is_admin()));

create policy profiles_update_own on public.profiles
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()));

-- Columns: what a user may change. role and account_status are NOT in the list,
-- so a user can never promote themselves or reactivate their own account.
revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
grant update (full_name, avatar_url) on public.profiles to authenticated;
-- No insert or delete grant: rows are created by the signup trigger only.