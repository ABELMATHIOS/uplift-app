-- UP-07 part 1c: storage policies for the avatars and tutor-documents buckets.
-- File path convention: <user_id>/<file name>, so the first folder is the owner.

-- ---------- avatars (public bucket: anyone can VIEW by URL; only the owner writes) ----------
create policy avatars_owner_select on storage.objects
  for select to authenticated
  using (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy avatars_owner_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and (select public.my_role()) is not null
  );

create policy avatars_owner_update on storage.objects
  for update to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and (select public.my_role()) is not null
  )
  with check (bucket_id = 'avatars' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy avatars_owner_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and (select public.my_role()) is not null
  );

-- ---------- tutor-documents (private bucket) ----------
-- Read: the owner and admins. Write: the owner, only a tutor, only while the application is draft or rejected.
create policy tutor_docs_select on storage.objects
  for select to authenticated
  using (
    bucket_id = 'tutor-documents'
    and ((storage.foldername(name))[1] = (select auth.uid())::text or (select public.is_admin()))
  );

create policy tutor_docs_insert on storage.objects
  for insert to authenticated
  with check (
    bucket_id = 'tutor-documents'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and (select public.my_role()) = 'tutor'
    and exists (select 1 from public.tutor_profiles tp
                where tp.user_id = (select auth.uid())
                  and tp.application_status in ('draft', 'rejected'))
  );

create policy tutor_docs_update on storage.objects
  for update to authenticated
  using (
    bucket_id = 'tutor-documents'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and (select public.my_role()) = 'tutor'
    and exists (select 1 from public.tutor_profiles tp
                where tp.user_id = (select auth.uid())
                  and tp.application_status in ('draft', 'rejected'))
  )
  with check (bucket_id = 'tutor-documents' and (storage.foldername(name))[1] = (select auth.uid())::text);

create policy tutor_docs_delete on storage.objects
  for delete to authenticated
  using (
    bucket_id = 'tutor-documents'
    and (storage.foldername(name))[1] = (select auth.uid())::text
    and (select public.my_role()) = 'tutor'
    and exists (select 1 from public.tutor_profiles tp
                where tp.user_id = (select auth.uid())
                  and tp.application_status in ('draft', 'rejected'))
  );