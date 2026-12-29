-- Enums
create type teaching_method as enum ('online', 'in_person', 'both');
create type application_status as enum ('draft', 'submitted', 'approved', 'rejected');
create type document_type as enum ('degree_certificate', 'teaching_certificate', 'id_document');

-- Keeps updated_at correct on every update
create function public.set_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

-- Catalog
create table public.subjects (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table public.levels (
  id uuid primary key default gen_random_uuid(),
  subject_id uuid not null references public.subjects(id) on delete cascade,
  name text not null,
  sort_order int not null default 0,
  unique (subject_id, name)
);
create index levels_subject_id_idx on public.levels(subject_id);

-- Students
create table public.student_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  grade text,
  school text,
  preferred_format teaching_method,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger student_profiles_set_updated_at
before update on public.student_profiles
for each row execute function public.set_updated_at();

-- Tutors
create table public.tutor_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  bio text,
  years_experience int check (years_experience is null or years_experience >= 0),
  hourly_rate_etb numeric(10,2) check (hourly_rate_etb is null or hourly_rate_etb > 0),
  teaching_method teaching_method,
  location text,
  application_status application_status not null default 'draft',
  rejection_reason text,
  submitted_at timestamptz,
  reviewed_at timestamptz,
  reviewed_by uuid references public.profiles(id),
  rating_avg numeric(3,2) not null default 0 check (rating_avg between 0 and 5),
  rating_count int not null default 0 check (rating_count >= 0),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create trigger tutor_profiles_set_updated_at
before update on public.tutor_profiles
for each row execute function public.set_updated_at();

create table public.tutor_documents (
  id uuid primary key default gen_random_uuid(),
  tutor_id uuid not null references public.tutor_profiles(user_id) on delete cascade,
  type document_type not null,
  storage_path text not null,
  uploaded_at timestamptz not null default now(),
  unique (tutor_id, type)
);

create table public.tutor_subjects (
  tutor_id uuid not null references public.tutor_profiles(user_id) on delete cascade,
  level_id uuid not null references public.levels(id) on delete cascade,
  primary key (tutor_id, level_id)
);
create index tutor_subjects_level_id_idx on public.tutor_subjects(level_id);

-- Weekly hours (clock times in East Africa Time; day_of_week 1 = Monday ... 7 = Sunday)
create table public.availability_rules (
  id uuid primary key default gen_random_uuid(),
  tutor_id uuid not null references public.tutor_profiles(user_id) on delete cascade,
  day_of_week smallint not null check (day_of_week between 1 and 7),
  start_time time not null,
  end_time time not null,
  check (end_time > start_time)
);
create index availability_rules_tutor_day_idx on public.availability_rules(tutor_id, day_of_week);

-- Security: closed by default, rules come in UP-07
alter table public.subjects enable row level security;
alter table public.levels enable row level security;
alter table public.student_profiles enable row level security;
alter table public.tutor_profiles enable row level security;
alter table public.tutor_documents enable row level security;
alter table public.tutor_subjects enable row level security;
alter table public.availability_rules enable row level security;