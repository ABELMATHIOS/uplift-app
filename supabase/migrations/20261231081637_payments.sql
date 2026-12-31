create type payment_status as enum ('pending', 'paid', 'failed');

-- One payment per booking. The amount is copied from the booking by the backend.
create table public.payments (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null unique references public.bookings(id) on delete restrict,
  amount_etb numeric(10,2) not null check (amount_etb > 0),
  currency text not null default 'ETB' check (currency = 'ETB'),
  status payment_status not null default 'pending',
  paid_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((status = 'paid') = (paid_at is not null))
);
create trigger payments_set_updated_at
before update on public.payments
for each row execute function public.set_updated_at();
create index payments_status_idx on public.payments(status);

-- Each try at paying. A payment can have several attempts, but only one can succeed.
create table public.payment_attempts (
  id uuid primary key default gen_random_uuid(),
  payment_id uuid not null references public.payments(id) on delete restrict,
  tx_ref text not null unique,
  amount_etb numeric(10,2) not null check (amount_etb > 0),
  currency text not null default 'ETB' check (currency = 'ETB'),
  status payment_status not null default 'pending',
  checkout_url text,
  chapa_reference text unique,
  verify_response jsonb,
  verified_at timestamptz,
  created_at timestamptz not null default now()
);
create index payment_attempts_payment_id_idx on public.payment_attempts(payment_id);
create unique index payment_attempts_one_paid_idx
  on public.payment_attempts(payment_id) where status = 'paid';

-- Every webhook we receive. The unique key makes duplicates harmless.
create table public.webhook_events (
  id uuid primary key default gen_random_uuid(),
  provider text not null default 'chapa',
  event_key text not null,
  tx_ref text,
  event_type text,
  payload jsonb not null,
  signature_valid boolean not null,
  received_at timestamptz not null default now(),
  processed_at timestamptz,
  processing_error text,
  unique (provider, event_key)
);
create index webhook_events_tx_ref_idx on public.webhook_events(tx_ref);

-- Closed to the API. Only the backend (service role) writes these tables.
alter table public.payments enable row level security;
alter table public.payment_attempts enable row level security;
alter table public.webhook_events enable row level security;