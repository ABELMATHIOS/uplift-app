# Booking state machine

The booking lifecycle of UpLift. Status changes happen **only** inside database functions; the app cannot update `bookings` or `sessions` directly ("the app asks, the database decides"). Times are in Addis Ababa time. The numbers (24 h, 60 min, 48 h) live in `platform_settings`.

## Statuses

`requested` → `accepted` → `confirmed` → `completed`, plus the endings `rejected`, `expired`, `cancelled_by_student`, `cancelled_by_tutor`.

## Transitions

| From | To | Who / what | Function | Built in |
|---|---|---|---|---|
| (none) | `requested` | student sends a request | `create_booking_request` | UP-16a |
| `requested` | `accepted` | tutor accepts before `respond_by` (24 h, never later than the start) | `respond_to_booking` | UP-16b |
| `requested` | `rejected` | tutor rejects | `respond_to_booking` | UP-16b |
| `requested` | `cancelled_by_student` | student withdraws | `cancel_booking` | UP-16c |
| `requested` | `expired` | tutor did not answer in time | expiry job | UP-17 |
| `accepted` | `confirmed` | payment verified as paid; a `sessions` row is created | payment confirmation | UP-22 |
| `accepted` | `cancelled_by_student` / `cancelled_by_tutor` | either side cancels before paying | `cancel_booking` | UP-16c |
| `accepted` | `expired` | student did not pay within 60 min (`pay_by`) | expiry job | UP-17 |
| `confirmed` | `cancelled_by_student` | student cancels **more than 48 h** before start; a refund request is opened for admin review | `cancel_booking` | UP-16c |
| `confirmed` | stays `confirmed`, `needs_admin_review` | student cancels 48 h or less before start (exactly 48 h counts as "not more"); tutor asks to cancel | `cancel_booking`, `request_tutor_cancellation` | UP-16c |
| `confirmed` | `completed` | both sides confirm, only after the start time | `confirm_session_completion` | UP-16d |

`rejected`, `expired`, the two `cancelled_*` states and `completed` are final. After the start time nothing can be cancelled.

## Sessions (one per paid booking)

`scheduled` → `completed` (both confirmed) · `scheduled` → `needs_review` (late cancellation or tutor request) · `scheduled` → `cancelled` (early paid cancellation).

## Money rules

- Commission 10%, tutor share 90%, calculated only in the backend.
- Payouts and refunds are reviewed and processed by hand and only recorded in the app.
- The app says a refund is "requested and reviewed". It never says money is "held" or "protected".

## Not decided by the database yet

- What an admin does with a `needs_admin_review` booking (approve cancellation, refuse it, or mark a dispute): UP-13 and later.
- Creating the tutor earning row when a lesson completes: UP-29.

## Related functions (not status changes)

| Function | What it does |
|---|---|
| `cancellation_preview` | read-only: what would happen if I cancelled now |
| `submit_review` | a student reviews a **completed** booking, once; updates the tutor's rating |
| `list_tutor_reviews` | public list of a tutor's reviews (first names only) |
| `start_conversation`, `send_message`, `mark_messages_read` | chat between a student and a tutor, allowed once a booking exists between them |
| `expire_stale_bookings` | run by a schedule, not by the app (UP-17) |