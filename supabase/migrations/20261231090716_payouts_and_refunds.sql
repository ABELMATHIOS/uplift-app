create type payout_status as enum ('prepared', 'paid');
create type refund_decision as enum ('requested', 'approved', 'rejected');
create type refund_processing as enum ('pending', 'processed');

-- A payout is recorded for one tutor and one period. A person makes the transfer by hand.
create table public.tutor_payouts (
  id uuid primary key default gen_random_uuid(),
  tutor_id uuid not null references public.tutor_profiles(user_id) on delete restrict,
  period_start date not null,
  period_end date not null,
  total_etb numeric(10,2) not null check (total_etb >= 0),
  status payout_status not null default 'prepared',
  transfer_reference text,
  paid_at timestamptz,
  paid_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),
  unique (tutor_id, period_start, period_end),
  check (period_end >= period_start),
  check ((status = 'paid') = (paid_at is not null)),
  check (status <> 'paid' or transfer_reference is not null)
);
create index tutor_payouts_status_idx on public.tutor_payouts(status);

-- Each earning can be in at most one payout.
create table public.payout_items (
  id uuid primary key default gen_random_uuid(),
  payout_id uuid not null references public.tutor_payouts(id) on delete restrict,
  earning_id uuid not null unique references public.tutor_earnings(id) on delete restrict,
  amount_etb numeric(10,2) not null check (amount_etb > 0)
);
create index payout_items_payout_id_idx on public.payout_items(payout_id);

-- Refund request, the decision, and the actual money movement are recorded separately.
create table public.refunds (
  id uuid primary key default gen_random_uuid(),
  payment_id uuid not null unique references public.payments(id) on delete restrict,
  booking_id uuid not null references public.bookings(id) on delete restrict,
  requested_by uuid references public.profiles(id),
  reason text,
  amount_etb numeric(10,2) not null check (amount_etb > 0),
  decision refund_decision not null default 'requested',
  decided_by uuid references public.profiles(id),
  decided_at timestamptz,
  decision_note text,
  processing refund_processing not null default 'pending',
  processed_by uuid references public.profiles(id),
  processed_at timestamptz,
  processing_reference text,
  created_at timestamptz not null default now(),
  check ((decision = 'requested') = (decided_at is null)),
  check (processing <> 'processed' or decision = 'approved'),
  check ((processing = 'processed') = (processed_at is not null))
);
create index refunds_booking_id_idx on public.refunds(booking_id);
create index refunds_decision_idx on public.refunds(decision);

alter table public.tutor_payouts enable row level security;
alter table public.payout_items enable row level security;
alter table public.refunds enable row level security;