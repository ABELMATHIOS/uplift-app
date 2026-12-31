-- Storage buckets. Who may upload is decided later (UP-07 policies).
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('avatars', 'avatars', true, 2097152, array['image/jpeg', 'image/png', 'image/webp']),
  ('tutor-documents', 'tutor-documents', false, 5242880, array['application/pdf', 'image/jpeg', 'image/png'])
on conflict (id) do nothing;

-- Reference data every environment needs.
insert into public.subjects (name) values
  ('Mathematics'), ('Physics'), ('English'), ('Chemistry'), ('Biology'), ('Computer Science')
on conflict (name) do nothing;

insert into public.levels (subject_id, name, sort_order)
select s.id, l.name, l.sort_order
from public.subjects s
join (values
  ('Mathematics', 'Grade 9', 9), ('Mathematics', 'Grade 10', 10),
  ('Mathematics', 'Grade 11', 11), ('Mathematics', 'Grade 12', 12),
  ('Physics', 'Grade 9', 9), ('Physics', 'Grade 10', 10),
  ('Physics', 'Grade 11', 11), ('Physics', 'Grade 12', 12),
  ('Physics', 'University', 13),
  ('English', 'Grade 8', 8), ('English', 'Grade 9', 9), ('English', 'Grade 10', 10),
  ('English', 'Grade 11', 11), ('English', 'Grade 12', 12),
  ('English', 'University', 13),
  ('Chemistry', 'Grade 9', 9), ('Chemistry', 'Grade 10', 10),
  ('Chemistry', 'Grade 11', 11), ('Chemistry', 'Grade 12', 12),
  ('Biology', 'Grade 9', 9), ('Biology', 'Grade 10', 10),
  ('Biology', 'Grade 11', 11), ('Biology', 'Grade 12', 12),
  ('Computer Science', 'University', 13)
) as l(subject, name, sort_order) on l.subject = s.name
on conflict (subject_id, name) do nothing;