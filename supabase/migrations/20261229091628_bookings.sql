create type booking_status as enum (
  'requested', 'accepted', 'confirmed', 'completed',
  'rejected', 'expired', 'cancelled_by_student', 'cancelled_by_tutor'
);
create type lesson_format as enum ('online', 'in_person');

create table public.bookings (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete restrict,
  tutor_id uuid not null references public.tutor_profiles(user_id) on delete restrict,
  level_id uuid not null references public.levels(id) on delete restrict,
  format lesson_format not null,
  status booking_status not null default 'requested',

  start_at timestamptz not null,
  end_at timestamptz not null,
  duration_minutes smallint not null
  check (duration_minutes between 60 and 240 and duration_minutes % 30 = 0),

  price_etb numeric(10,2) not null check (price_etb > 0),
  student_note text,
  meeting_link text,
  meeting_location text,

  respond_by timestamptz,
  pay_by timestamptz,
  accepted_at timestamptz,
  cancelled_at timestamptz,
  cancellation_reason text,

  needs_admin_review boolean not null default false,
  disputed boolean not null default false,

  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),

  check (student_id <> tutor_id),
  check (end_at - start_at = duration_minutes * interval '1 minute'),
  constraint bookings_no_overlap exclude using gist (
    tutor_id with =,
    tstzrange(start_at, end_at) with &&
  ) where (status in ('accepted', 'confirmed'))
);

create trigger bookings_set_updated_at
before update on public.bookings
for each row execute function public.set_updated_at();

create index bookings_student_status_idx on public.bookings(student_id, status);
create index bookings_tutor_status_idx on public.bookings(tutor_id, status);
create index bookings_tutor_start_idx on public.bookings(tutor_id, start_at);
create index bookings_level_id_idx on public.bookings(level_id);
create index bookings_respond_by_idx on public.bookings(respond_by) where status = 'requested';
create index bookings_pay_by_idx on public.bookings(pay_by) where status = 'accepted';

alter table public.bookings enable row level security;