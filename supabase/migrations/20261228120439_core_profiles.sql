create extension if not exists btree_gist;

create type user_role as enum ('student', 'tutor', 'admin');
create type account_status as enum ('active', 'pending', 'suspended');

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  role user_role not null default 'student',
  account_status account_status not null default 'active',
  full_name text,
  avatar_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  new_role user_role := (
    case when new.raw_user_meta_data ->> 'role' = 'tutor'
         then 'tutor' else 'student' end
  )::user_role;
begin
  insert into public.profiles (id, role, account_status, full_name)
  values (
    new.id,
    new_role,
    (case when new_role = 'tutor' then 'pending' else 'active' end)::account_status,
    new.raw_user_meta_data ->> 'full_name'
  );
  return new;
end;
$$;

create trigger on_auth_user_created
after insert on auth.users
for each row execute function public.handle_new_user();