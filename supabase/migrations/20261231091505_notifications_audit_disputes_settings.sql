create type dispute_status as enum ('open', 'resolved');

create table public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  type text not null,
  title text not null,
  body text,
  data jsonb not null default '{}'::jsonb,
  read_at timestamptz,
  created_at timestamptz not null default now()
);
create index notifications_user_created_idx on public.notifications(user_id, created_at desc);
create index notifications_user_unread_idx on public.notifications(user_id) where read_at is null;

-- Every admin action is recorded here. Rows can never be changed or deleted.
create table public.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid references public.profiles(id) on delete restrict,
  action text not null,
  entity_type text not null,
  entity_id uuid,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);
create index audit_logs_entity_idx on public.audit_logs(entity_type, entity_id);
create index audit_logs_created_idx on public.audit_logs(created_at desc);

create function public.block_audit_log_changes()
returns trigger language plpgsql as $$
begin
  raise exception 'audit_logs rows cannot be changed or deleted';
end;
$$;
create trigger audit_logs_append_only
before update or delete on public.audit_logs
for each row execute function public.block_audit_log_changes();

create table public.disputes (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete restrict,
  session_id uuid references public.sessions(id) on delete restrict,
  opened_by uuid references public.profiles(id) on delete restrict,
  reason text not null,
  status dispute_status not null default 'open',
  resolution_note text,
  resolved_by uuid references public.profiles(id),
  resolved_at timestamptz,
  created_at timestamptz not null default now(),
  check ((status = 'resolved') = (resolved_at is not null))
);
create index disputes_booking_id_idx on public.disputes(booking_id);
create index disputes_status_idx on public.disputes(status);

-- One row only. Holds the business rules the backend reads.
create table public.platform_settings (
  id boolean primary key default true check (id),
  commission_rate numeric(5,4) not null default 0.10 check (commission_rate between 0 and 1),
  refund_window_hours int not null default 48 check (refund_window_hours > 0),
  tutor_response_hours int not null default 24 check (tutor_response_hours > 0),
  payment_deadline_minutes int not null default 60 check (payment_deadline_minutes > 0),
  updated_at timestamptz not null default now(),
  updated_by uuid references public.profiles(id)
);
create trigger platform_settings_set_updated_at
before update on public.platform_settings
for each row execute function public.set_updated_at();
insert into public.platform_settings default values;

alter table public.notifications enable row level security;
alter table public.audit_logs enable row level security;
alter table public.disputes enable row level security;
alter table public.platform_settings enable row level security;