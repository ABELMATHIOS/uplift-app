# UpLift database

The database is PostgreSQL on Supabase. Every change is a migration file in `supabase/migrations/`, applied to the dev project with `supabase db push --remote`. The migration files are the source of truth, and this page is a map of them.

Migrations so far, in order:

| File | What it adds |
|---|---|
| `core_profiles` | `user_role` and `account_status` enums, `profiles`, sign-up trigger, `btree_gist` extension |
| `tutor_and_catalog` | `subjects`, `levels`, `student_profiles`, `tutor_profiles`, `tutor_documents`, `tutor_subjects`, `availability_rules`, `set_updated_at` trigger function |
| `bookings` | `bookings` with the overlap rule |
| `payments` | `payments`, `payment_attempts`, `webhook_events` |
| `sessions_and_earnings` | `sessions`, `tutor_earnings` |
| `payouts_and_refunds` | `tutor_payouts`, `payout_items`, `refunds` |
| `messaging_and_reviews` | `conversations`, `messages`, `reviews` |
| `notifications_audit_disputes_settings` | `notifications`, `audit_logs`, `disputes`, `platform_settings` |
| `storage_and_reference_data` | Storage buckets, subjects and levels |

## Diagram

```mermaid
erDiagram
    profiles ||--o| student_profiles : "has"
    profiles ||--o| tutor_profiles : "has"
    profiles ||--o{ bookings : "student books"
    profiles ||--o{ conversations : "student"
    profiles ||--o{ notifications : "receives"
    profiles ||--o{ audit_logs : "acts"

    subjects ||--o{ levels : "has"
    tutor_profiles ||--o{ tutor_subjects : "teaches"
    levels ||--o{ tutor_subjects : "taught at"
    tutor_profiles ||--o{ availability_rules : "weekly hours"
    tutor_profiles ||--o{ tutor_documents : "uploads"

    tutor_profiles ||--o{ bookings : "receives"
    levels ||--o{ bookings : "for"
    bookings ||--o| payments : "paid by"
    payments ||--o{ payment_attempts : "tries"
    bookings ||--o| sessions : "becomes"
    sessions ||--o| tutor_earnings : "earns"
    sessions ||--o| reviews : "reviewed in"
    tutor_profiles ||--o{ tutor_payouts : "paid"
    tutor_payouts ||--o{ payout_items : "contains"
    tutor_earnings ||--o| payout_items : "paid in"
    payments ||--o| refunds : "refunded by"
    bookings ||--o{ refunds : "about"
    bookings ||--o{ disputes : "disputed"
    tutor_profiles ||--o{ conversations : "tutor"
    conversations ||--o{ messages : "contains"

    webhook_events {
        text event_key "unique with provider"
    }
    platform_settings {
        boolean id "always true, one row"
    }
```

`webhook_events` and `platform_settings` stand alone. A webhook event is linked to a payment attempt only by its `tx_ref` text, and settings are a single row.

## The rules the database enforces itself

| Rule | Where |
|---|---|
| Sign-up creates a profile. Only `tutor` is accepted from sign-up data, anything else becomes `student`. Tutors start `pending`. | `handle_new_user` trigger |
| Two accepted or confirmed bookings of one tutor cannot overlap in time. | `bookings_no_overlap` (exclusion constraint) |
| Lesson length is 60 to 240 minutes in 30-minute steps, and the end time must match it. | `bookings` checks |
| A booking has at most one payment. | `payments.booking_id` unique |
| A payment can have many attempts but only one `paid` attempt. | `payment_attempts_one_paid_idx` |
| `tx_ref` is unique. A duplicate webhook is ignored. | `payment_attempts.tx_ref`, `webhook_events (provider, event_key)` |
| `paid` and `paid_at` always agree. | `payments` check |
| A session is `completed` only with both confirmations. One session per booking. | `sessions` checks and unique |
| One earning per session. Gross equals commission plus net. | `tutor_earnings` |
| An earning can be in only one payout. A payout is `paid` only with a transfer reference. | `payout_items.earning_id` unique, `tutor_payouts` check |
| Money is refunded only after approval. Decision and processing are separate. One refund per payment. | `refunds` checks |
| One review per session, rating 1 to 5. | `reviews` |
| Audit log rows cannot be changed or deleted. | `audit_logs_append_only` trigger |
| There is exactly one `platform_settings` row. | `id boolean ... check (id)` |

Records that involve money or evidence use `on delete restrict`, so they cannot disappear by accident.

## Security model

- Row Level Security is on for every table. No rules or grants exist yet, so the API cannot read or write anything until UP-07 adds the policies.
- Booking, payment, session, earning, payout and refund status changes happen only through database functions or Edge Functions using the service role, never directly from an app.
- The anon key goes in the apps. The service-role key, the Chapa secret and the webhook secret stay in Supabase secrets.

## Not modelled yet

- Rounding of the price and commission to whole ETB is still to be confirmed.
- Fees and tax on the tutor's 90% share are not modelled.
- Tutor price is an hourly rate (`tutor_profiles.hourly_rate_etb`). The booking function stores the calculated price on each booking.
- Policies, grants and the booking, payment and expiry functions come in UP-07, UP-16 and UP-17.

## How to change the database

1. `supabase migration new <name>` and write the SQL.
2. Rehearse it in the SQL Editor inside `begin;` ... `rollback;`.
3. Commit, open a PR, merge.
4. `git checkout main`, `git pull`, then `supabase db push --remote`. Read the `Target:` line.
5. Never edit a migration after it has been applied. Make a new one.