-- 1. Profiles (extends Supabase auth.users)
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  role text not null check (role in ('student', 'tutor', 'admin')),
  account_status text not null default 'approved' check (account_status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now()
);

-- 2. Tutor Profiles
create table public.tutor_profiles (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  bio text,
  subjects text[] not null default '{}',
  hourly_rate numeric(10,2) not null,
  session_mode text not null check (session_mode in ('online', 'in_person', 'both')),
  rating_avg numeric(3,2) not null default 0.0
);

-- 3. Bookings (matches your 8-state matrix)
create table public.bookings (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id),
  tutor_id uuid not null references public.profiles(id),
  subject text not null,
  scheduled_start timestamptz not null,
  duration_minutes int not null default 60,
  total_amount numeric(10,2) not null,
  status text not null default 'pending' check (
    status in ('pending', 'accepted', 'verifying', 'confirmed', 'rejected', 'expired', 'cancelled', 'disputed')
  ),
  chapa_tx_ref text unique,
  session_link text,
  created_at timestamptz not null default now()
);

-- 4. In-App Messages
create table public.messages (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  sender_id uuid not null references public.profiles(id),
  body text not null,
  created_at timestamptz not null default now()
);

-- 5. Post-Session Reviews
create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid unique not null references public.bookings(id) on delete cascade,
  student_id uuid not null references public.profiles(id),
  tutor_id uuid not null references public.profiles(id),
  rating int not null check (rating between 1 and 5),
  comment text,
  created_at timestamptz not null default now()
);