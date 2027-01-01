-- UP-07 part 2a: approved-tutor helper, admin-only tables, money tables locked for the app.

-- Helper: is this user an approved, active tutor? Used by functions and later policies.
create function public.is_tutor_approved(p_user uuid)
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.tutor_profiles tp
    join public.profiles p on p.id = tp.user_id
    where tp.user_id = p_user
      and tp.application_status = 'approved'
      and p.role = 'tutor'
      and p.account_status = 'active'
  )
$$;

revoke all on function public.is_tutor_approved(uuid) from public;
grant execute on function public.is_tutor_approved(uuid) to authenticated;

-- Admin-read-only tables. Nobody writes them from the app: audit rows and settings
-- changes come from database functions, and webhook events from the server.
revoke all on public.audit_logs, public.webhook_events, public.platform_settings from anon, authenticated;
grant select on public.audit_logs, public.webhook_events, public.platform_settings to authenticated;

create policy audit_logs_admin_read on public.audit_logs
  for select to authenticated using ((select public.is_admin()));

create policy webhook_events_admin_read on public.webhook_events
  for select to authenticated using ((select public.is_admin()));

create policy platform_settings_admin_read on public.platform_settings
  for select to authenticated using ((select public.is_admin()));

-- Money and lifecycle tables: the app gets NO direct access at all.
-- Only database functions and the server change them. Read access for each screen
-- (my payments, my earnings, ...) is added later, table by table, with its feature.
revoke all on
  public.payments, public.payment_attempts, public.sessions, public.tutor_earnings,
  public.tutor_payouts, public.payout_items, public.refunds, public.disputes
from anon, authenticated;