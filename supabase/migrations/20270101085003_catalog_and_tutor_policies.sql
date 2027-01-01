-- UP-07 part 1b: policies and grants for catalog, student/tutor profiles,
-- tutor documents, tutor subjects and availability.

-- Helper: the caller's role, or null if not logged in or suspended.
-- Suspended users keep their login but lose every write permission below.
create function public.my_role()
returns public.user_role
language sql
stable
security definer
set search_path = ''
as $$
  select role from public.profiles
  where id = auth.uid()
    and account_status in ('active', 'pending')
$$;

revoke all on function public.my_role() from public;
grant execute on function public.my_role() to authenticated;

-- ---------- Catalog: anyone may read, nobody may write from the app ----------
revoke all on public.subjects, public.levels from anon, authenticated;
grant select on public.subjects, public.levels to anon, authenticated;

create policy subjects_read_active on public.subjects
  for select to anon, authenticated
  using (is_active);

create policy levels_read_of_active_subject on public.levels
  for select to anon, authenticated
  using (exists (select 1 from public.subjects s where s.id = subject_id and s.is_active));

-- ---------- student_profiles ----------
revoke all on public.student_profiles from anon, authenticated;
grant select on public.student_profiles to authenticated;
grant insert (user_id, grade, school, preferred_format) on public.student_profiles to authenticated;
grant update (grade, school, preferred_format) on public.student_profiles to authenticated;

create policy student_profiles_select on public.student_profiles
  for select to authenticated
  using (user_id = (select auth.uid()) or (select public.is_admin()));

create policy student_profiles_insert_own on public.student_profiles
  for insert to authenticated
  with check (user_id = (select auth.uid()) and (select public.my_role()) = 'student');

create policy student_profiles_update_own on public.student_profiles
  for update to authenticated
  using (user_id = (select auth.uid()) and (select public.my_role()) = 'student')
  with check (user_id = (select auth.uid()));

-- ---------- tutor_profiles ----------
-- Only the owner and admins read this table (it holds rejection reasons and reviewer ids).
-- Students see tutors through search_tutors() and a public-profile function, never directly.
revoke all on public.tutor_profiles from anon, authenticated;
grant select on public.tutor_profiles to authenticated;
grant insert (user_id, bio, years_experience, hourly_rate_etb, teaching_method, location)
  on public.tutor_profiles to authenticated;
grant update (bio, years_experience, hourly_rate_etb, teaching_method, location)
  on public.tutor_profiles to authenticated;

create policy tutor_profiles_select on public.tutor_profiles
  for select to authenticated
  using (user_id = (select auth.uid()) or (select public.is_admin()));

create policy tutor_profiles_insert_own on public.tutor_profiles
  for insert to authenticated
  with check (user_id = (select auth.uid()) and (select public.my_role()) = 'tutor');

create policy tutor_profiles_update_own on public.tutor_profiles
  for update to authenticated
  using (user_id = (select auth.uid()) and (select public.my_role()) = 'tutor')
  with check (user_id = (select auth.uid()));

-- ---------- tutor_documents ----------
-- A tutor may add or replace documents only while the application is draft or rejected.
revoke all on public.tutor_documents from anon, authenticated;
grant select, delete on public.tutor_documents to authenticated;
grant insert (tutor_id, type, storage_path) on public.tutor_documents to authenticated;
grant update (storage_path) on public.tutor_documents to authenticated;

create policy tutor_documents_select on public.tutor_documents
  for select to authenticated
  using (tutor_id = (select auth.uid()) or (select public.is_admin()));

create policy tutor_documents_insert_own on public.tutor_documents
  for insert to authenticated
  with check (
    tutor_id = (select auth.uid())
    and (select public.my_role()) = 'tutor'
    and exists (select 1 from public.tutor_profiles tp
                where tp.user_id = (select auth.uid())
                  and tp.application_status in ('draft', 'rejected'))
  );

create policy tutor_documents_update_own on public.tutor_documents
  for update to authenticated
  using (
    tutor_id = (select auth.uid())
    and (select public.my_role()) = 'tutor'
    and exists (select 1 from public.tutor_profiles tp
                where tp.user_id = (select auth.uid())
                  and tp.application_status in ('draft', 'rejected'))
  )
  with check (tutor_id = (select auth.uid()));

create policy tutor_documents_delete_own on public.tutor_documents
  for delete to authenticated
  using (
    tutor_id = (select auth.uid())
    and (select public.my_role()) = 'tutor'
    and exists (select 1 from public.tutor_profiles tp
                where tp.user_id = (select auth.uid())
                  and tp.application_status in ('draft', 'rejected'))
  );

-- ---------- tutor_subjects ----------
revoke all on public.tutor_subjects from anon, authenticated;
grant select, insert, delete on public.tutor_subjects to authenticated;

create policy tutor_subjects_select on public.tutor_subjects
  for select to authenticated
  using (tutor_id = (select auth.uid()) or (select public.is_admin()));

create policy tutor_subjects_insert_own on public.tutor_subjects
  for insert to authenticated
  with check (tutor_id = (select auth.uid()) and (select public.my_role()) = 'tutor');

create policy tutor_subjects_delete_own on public.tutor_subjects
  for delete to authenticated
  using (tutor_id = (select auth.uid()) and (select public.my_role()) = 'tutor');

-- ---------- availability_rules ----------
revoke all on public.availability_rules from anon, authenticated;
grant select, delete on public.availability_rules to authenticated;
grant insert (tutor_id, day_of_week, start_time, end_time) on public.availability_rules to authenticated;
grant update (day_of_week, start_time, end_time) on public.availability_rules to authenticated;

create policy availability_select on public.availability_rules
  for select to authenticated
  using (tutor_id = (select auth.uid()) or (select public.is_admin()));

create policy availability_insert_own on public.availability_rules
  for insert to authenticated
  with check (tutor_id = (select auth.uid()) and (select public.my_role()) = 'tutor');

create policy availability_update_own on public.availability_rules
  for update to authenticated
  using (tutor_id = (select auth.uid()) and (select public.my_role()) = 'tutor')
  with check (tutor_id = (select auth.uid()));

create policy availability_delete_own on public.availability_rules
  for delete to authenticated
  using (tutor_id = (select auth.uid()) and (select public.my_role()) = 'tutor');