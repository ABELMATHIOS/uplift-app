create type session_status as enum ('scheduled', 'completed', 'needs_review', 'cancelled');
create type earning_status as enum ('eligible', 'on_review', 'paid_out');

-- One session per confirmed booking. Both people must confirm it happened.
create table public.sessions (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null unique references public.bookings(id) on delete restrict,
  status session_status not null default 'scheduled',
  student_confirmed_at timestamptz,
  tutor_confirmed_at timestamptz,
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((status = 'completed') = (completed_at is not null)),
  check (
    status <> 'completed'
    or (student_confirmed_at is not null and tutor_confirmed_at is not null)
  )
);
create trigger sessions_set_updated_at
before update on public.sessions
for each row execute function public.set_updated_at();
create index sessions_status_idx on public.sessions(status);

-- One earning per completed session: price, commission and tutor share, all stored.
create table public.tutor_earnings (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null unique references public.sessions(id) on delete restrict,
  tutor_id uuid not null references public.tutor_profiles(user_id) on delete restrict,
  gross_etb numeric(10,2) not null check (gross_etb > 0),
  commission_rate numeric(5,4) not null check (commission_rate between 0 and 1),
  commission_etb numeric(10,2) not null check (commission_etb >= 0),
  net_etb numeric(10,2) not null check (net_etb >= 0),
  status earning_status not null default 'eligible',
  created_at timestamptz not null default now(),
  check (gross_etb = commission_etb + net_etb)
);
create index tutor_earnings_tutor_status_idx on public.tutor_earnings(tutor_id, status);

alter table public.sessions enable row level security;
alter table public.tutor_earnings enable row level security;