# UpLift
# Software Design and Architecture (SDA)

| Document Information | Details |
|---|---|
| Project | UpLift |
| Document Version | 1.2 |
| Date | 1 January 2027 |
| Status | Updated for MVP planning — pending team review |
| Architecture | Modular Monolithic |
| System Structure | Client-Server |
| Mobile Application | Flutter (Dart) |
| Backend Platform | Supabase |
| Database | PostgreSQL |
| Admin Dashboard | Next.js (confirmed) |
| Payment Provider | Chapa |

---

# Changes from Version 1.0

| # | Section | Change | Reason |
|---|---|---|---|
| 1 | 1.3 | Scope split into "MVP" and "Postponed". Refunds and disputes are recorded, not fully managed in screens. | Six-week MVP |
| 2 | 4.2 | Admin dashboard limited to six screens. | Keep admin small |
| 3 | 5.3, 8 | Booking uses **preferred-time requests only**, checked against the tutor's weekly hours. Published slots are postponed. | Matches the designs; less work |
| 4 | 6.1 | `availability_slots` replaced by `availability_rules` (weekly hours). Added `student_profiles`, `levels`, `tutor_documents`, `conversations`, `notifications`, `audit_logs`, `webhook_events`, `platform_settings`. | Needed by the designs and by safe payment handling |
| 5 | 5.5, 8.4 | Payment stages (collection, verification, settlement, payout) are listed separately, with what is and is not verified about Chapa. | Avoid claiming escrow or delayed payouts that are not verified |
| 6 | 8 | Added: disputed or unconfirmed sessions are excluded from payouts; tutors may request cancellation of a confirmed lesson; refunds and payouts are recorded and processed by a person. | Decisions D4, D5, D6 |
| 7 | 5.4 | Lessons with no confirmations are not completed automatically; they appear in the admin exceptions list. | Resolves part of open item 6 |
| 8 | 10 | Open items updated: Next.js and tutor documents resolved. | Decisions D9, D1 |
| 9 | 11 | New section listing postponed features. | Nothing forgotten |
| 10 | 4.3, 10 | Email confirmation is turned off for the demo. | Open item 8 resolved |
| 11 | 5.3 | Lesson duration is 60 to 240 minutes in 30-minute steps; a lesson must fit inside one of the tutor's weekly availability blocks; times are in Addis Ababa time. | Built in UP-16a |
| 12 | 8.2 | After the start time a lesson can no longer be cancelled in the app; a problem with a lesson is handled by an admin. A late cancellation is flagged for review, not cancelled automatically. | Built in UP-16c |
| 13 | 8.3 | Expiry of unanswered requests and unpaid bookings runs every 5 minutes. | Built in UP-17 |
| 14 | 5.4 | Chat opens once a booking exists between the student and the tutor; admins can read conversations. Reviews are made by the student of a completed booking, once. | Built in UP-07 |

---

# 1. Introduction

## 1.1 Project Overview

UpLift is a tutoring marketplace that connects students with tutors. Students can discover tutors, request tutoring sessions, make payments, and review their learning experiences.

Tutors can register, submit applications for approval, manage their profiles and availability, respond to booking requests, and track their earnings.

Administrators monitor and manage the platform through a separate web dashboard.

The system consists of:
- A mobile application for students and tutors.
- A web dashboard for administrators.
- A shared backend infrastructure.

## 1.2 Objectives

- Connect students with qualified tutors.
- Support online and in-person tutoring.
- Provide a reliable booking and payment process.
- Allow tutors to manage availability and see their earnings.
- Provide administrative oversight of platform operations.
- Protect user information and transactions.

## 1.3 Project Scope

**Included in the first release (MVP):**
- Registration, login, password reset and session management.
- Tutor application with document upload, and administrator approval.
- Student and tutor profiles; tutor subjects, levels and teaching method.
- Tutor discovery, search and filtering.
- Weekly availability and preferred-time booking requests.
- Chapa payment collection with server-side verification.
- Session tracking with confirmation by both parties.
- Cancellation with refund-eligibility rules; refund requests are recorded.
- Tutor earnings records and payout status records.
- Basic in-app notifications.
- Basic text messaging between a student and a tutor who share a booking.
- Ratings and reviews (first feature to postpone if the schedule slips).
- Minimal administrative management.

**Outside the first release:** see Section 11.

---

# 2. Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Mobile application |
| Dart | Mobile programming language |
| Supabase | Backend-as-a-Service |
| PostgreSQL | Relational database |
| Supabase Auth | Authentication |
| Supabase Storage | File storage |
| Supabase Realtime | Real-time updates |
| Supabase Edge Functions | Server-side operations |
| Next.js | Admin dashboard |
| Chapa | Payment processing |
| GitHub | Version control and collaboration |

Supabase is selected to provide managed backend services, reducing the need to develop and maintain a traditional backend infrastructure.

---

# 3. System Architecture

## 3.1 Architectural Style

UpLift adopts a **Modular Monolithic Architecture** with a **Client-Server structure**.

The system uses Supabase as its Backend-as-a-Service platform.

The application is organized into logical modules with separate responsibilities rather than independent microservices.

This approach is appropriate for the project's scope because it provides clear separation of functionality without the deployment and communication complexity of microservices.

## 3.2 Architecture Diagram

```text
                  UpLift System
                       |
             +---------+---------+
             |                   |
       Flutter Mobile       Admin Dashboard
        Application             Next.js
       (Student/Tutor)         (Admin)
             |                   |
             +---------+---------+
                       |
                Supabase Backend
                       |
         +-------------+-------------+
         |             |             |
      Supabase      PostgreSQL     Storage
        Auth         Database
         |             |
         +-------------+
                       |
                Edge Functions
                       |
                External Services
                       |
                     Chapa
```

## 3.3 Functional Modules

| Module | Responsibility |
|---|---|
| Authentication | Registration, login, password reset |
| User Management | Profiles and account status |
| Tutor Management | Tutor applications and approval |
| Tutor Discovery | Search and tutor profiles |
| Availability | Tutor weekly hours |
| Booking | Booking requests, status, deadlines, cancellation |
| Payment | Payment initiation, verification, reconciliation |
| Session Management | Session tracking and completion |
| Earnings | Commission, tutor earnings, payout records |
| Notifications | In-app events |
| Messaging | Student-tutor communication |
| Reviews | Ratings and feedback |
| Administration | Applications, users, payment monitoring |

These are logical modules, not separate microservices.

## 3.4 Where logic lives

- **Postgres functions** perform state changes that must be atomic (create, accept, cancel, confirm a booking; apply a verified payment). Clients cannot update booking, payment, refund, earnings or payout tables directly.
- **Edge Functions** perform work that needs a secret or an outside call (Chapa initialize, webhook, reconcile).
- **Flutter and admin clients** only display data and call these functions.

---

# 4. System Components and User Roles

## 4.1 Mobile Application

The Flutter application serves students and tutors.

**Student features:**
- Registration, login and password reset.
- Profile with name, grade and preferred lesson format.
- Tutor discovery, search and filters (subject, level, price, location, teaching method, day of week).
- Tutor profile viewing.
- Preferred-time booking requests.
- Booking status, payment and cancellation.
- Session completion confirmation.
- Notifications, messaging, reviews.

**Tutor features:**
- Registration and application with documents.
- Profile, subjects, levels and teaching method.
- Weekly availability.
- Booking acceptance (with meeting link or location) and rejection.
- Lessons list, completion confirmation, and a request to cancel a confirmed lesson.
- Earnings and payout status.
- Notifications and messaging.

## 4.2 Admin Dashboard

The administrator dashboard is intentionally small. It allows administrators to:
- Sign in securely (admin role provisioned in the database).
- Review tutor applications and approve or reject them with a note.
- View users and suspend or reactivate accounts, with a reason.
- View bookings and payments, including payment status, the Chapa reference, refund status and payout status, with exceptions highlighted.

Administrators **cannot** mark a payment as successful. Payment status changes only from verified backend information.

## 4.3 User Roles and Approval

| Role | Approval Requirement |
|---|---|
| Student | No manual admin approval |
| Tutor | Admin approval required |
| Administrator | Securely provisioned in the database |

Students can use the platform after registration. Email confirmation is turned **off** for the first release and the demo, so a student can use the app straight after registering. If it is turned on later, a student must confirm their email address first. This is the only "verification" required.

Tutors must be approved before appearing in student searches or receiving bookings.

Users cannot grant themselves administrator privileges.

---

# 5. Core System Workflows

## 5.1 Registration and Tutor Approval

**Student:** Registers, completes the profile step (name, grade, preferred format), and accesses student features.

**Tutor:** Registers, submits an application (subjects, levels, price, teaching method, location, years of experience, and uploads of a degree certificate, a teaching certificate and an ID document), waits for administrator review, and gains tutor access after approval. A rejected tutor sees the reason and may edit and resubmit.

Tutor application status and account status are managed separately.

## 5.2 Tutor Discovery

Students can search and filter tutors by:
- Subject.
- Level or grade.
- Price range.
- Location.
- Teaching method.
- Day of week (availability).
- Sorting by rating or price.

Only approved and active tutors with at least one subject and one availability rule appear in searches.

Tutors select one of three teaching methods: Online, In-person, or Both. Students can select only the teaching methods supported by the tutor.

## 5.3 Booking Workflow

The first release supports **preferred-time requests**: the student proposes a date and time, and the tutor reviews the request. The system checks the proposed time against the tutor's weekly hours and against existing accepted or confirmed bookings. A lesson lasts 60 to 240 minutes in 30-minute steps, must fit inside one of the tutor's weekly availability blocks on one day, and times are read in Addis Ababa time. Published slot selection is postponed (Section 11).

```text
Student Selects Tutor
        |
Chooses Subject, Date/Time, Duration, Format
        |
Submits Booking Request  (valid time, no overlap)
        |
Tutor Reviews Request (24 hours)
        |
   +----+----+
   |         |
 Accept    Reject / Expire
   |
Student Pays (60 minutes)
   |
Backend Verifies Payment
   |
Booking Confirmed
```

The database prevents conflicting reservations for a tutor.

## 5.4 Session Workflow

- A confirmed booking creates a session record. Only verified payment can create it.
- Online sessions use an external meeting link entered by the tutor; in-person sessions use a location entered by the tutor. Both are shown to the student only after payment.
- Both student and tutor must confirm session completion, and only after the session start time.
- A tutor may request cancellation of a confirmed lesson; this flags the booking for administrative review.
- Lessons that end without both confirmations are **not** completed automatically. They are flagged for administrative review and are excluded from payouts until resolved.

## 5.5 Payment Workflow

1. Tutor accepts a booking.
2. Student receives a payment request and pays through Chapa's hosted checkout.
3. Backend verifies the payment with Chapa (amount, currency and reference must match the booking).
4. Booking becomes confirmed.
5. Both parties confirm session completion.
6. Eligible tutor earnings are recorded.
7. Monthly payout records are prepared.

Payment, booking, session, refund, earnings and payout statuses remain separate.

**Stages, kept distinct** (see Section 8.4 for what is verified):
- **Collection:** the student pays through Chapa.
- **Verification:** the backend confirms the payment with Chapa. Only this confirms a booking.
- **Settlement:** money reaching UpLift's account. Timing and fees are not yet verified.
- **Payout:** paying tutors. In the first release, payouts are only **recorded**; a person transfers the money and records the reference.

UpLift must not describe payments to users as "held" or "protected" until Chapa's capabilities and Ethiopian requirements are verified.

---

# 6. Database Design

UpLift uses PostgreSQL through Supabase.

The database follows a relational model using UUID identifiers, foreign keys, constraints, and indexes. All times are stored in UTC and displayed in East Africa Time (UTC+3).

## 6.1 Main Entities

| Entity | Purpose |
|---|---|
| profiles | General user information, role, account status |
| student_profiles | Grade, school, preferred lesson format |
| tutor_profiles | Tutor details, application status, rating summary |
| tutor_documents | Uploaded verification documents (private storage) |
| subjects, levels | Tutoring subjects and academic levels |
| tutor_subjects | Tutor-subject-level relationships |
| availability_rules | Tutor weekly hours (replaces `availability_slots`) |
| bookings | Booking requests, schedule, status, price, deadlines, review flag |
| payments | Payment records (unique reference) |
| payment_attempts | Individual payment attempts |
| webhook_events | Received Chapa events, used to ignore duplicates |
| sessions | Tutoring sessions and the two completion confirmations |
| tutor_earnings | Gross, commission and net per completed session |
| tutor_payouts, payout_items | Monthly payout records |
| refunds | Refund requests, decision and processing, recorded separately |
| conversations, messages | Student-tutor communication |
| reviews | Student feedback |
| notifications | In-app notifications |
| audit_logs | Administrator actions |
| disputes | Cases requiring admin review (no screen in the first release) |
| platform_settings | Commission rate, refund window, deadlines (read-only in the first release) |

## 6.2 Main Relationships

- A user has one general profile; a student has a student profile; a tutor has a tutor profile.
- Tutors can teach multiple subject-level combinations and have weekly availability rules.
- Students can create multiple bookings; tutors can receive multiple bookings.
- A booking has one payment with one or more payment attempts.
- A confirmed booking has one session.
- A completed session generates one earning and can receive one review.
- Payouts contain eligible earning records.
- A conversation links one student and one tutor who share a booking.

## 6.3 Booking Statuses

`requested`, `accepted` (awaiting payment), `confirmed` (paid), `completed`, `rejected`, `expired`, `cancelled_by_student`, `cancelled_by_tutor`. A booking may also carry the flags `needs_admin_review` and `disputed`. Statuses change only through database functions.

The detailed table columns, constraints, and relationships are maintained in the database design document and Supabase migrations.

---

# 7. Security Architecture

Security is enforced through Supabase Auth, PostgreSQL, RLS, and secure server-side operations.

## 7.1 Authentication and Authorization

- Supabase Auth manages user authentication.
- User roles determine permitted operations.
- Users cannot change their own role or account status.
- Tutors cannot approve their own applications.
- Administrative operations require backend authorization and are written to the audit log.
- Suspended users are blocked by the app and by RLS.

## 7.2 Row Level Security

RLS must be enabled on every table exposed through the Supabase API.

Examples:
- Students access their own bookings.
- Tutors access bookings assigned to them.
- Users update only permitted profile information.
- Conversations are accessible only to their participants.
- Payment, refund, earnings and payout tables are read-only for participants and written only by the backend.
- Administrative access is restricted to authorized administrators.

## 7.3 Data and Payment Security

- Payment initiation and verification happen server-side; the amount always comes from the database.
- Webhook signatures must be validated using the raw request body.
- Every webhook is verified with Chapa before it changes any status.
- Duplicate payment notifications must not create duplicate records.
- Payments are reconciled if a webhook is missed.
- Chapa secret credentials must never be exposed in client applications.
- Supabase service-role credentials must never be exposed in the mobile application or browser.
- Private tutor verification documents use restricted storage and short-lived signed links for admin viewing.

---

# 8. Confirmed Business Rules

The following business decisions are confirmed and serve as the source of truth for implementation.

| Business Rule | Decision |
|---|---|
| Platform commission | 10% |
| Tutor share | 90% (before any applicable fees and taxes) |
| Full-refund eligibility | Cancellation **more than** 48 hours before the session (exactly 48 hours needs review) |
| Tutor response deadline | 24 hours |
| Student payment deadline | 60 minutes after tutor acceptance |
| Student manual approval | Not required |
| Tutor approval | Required |
| Teaching methods | Online, in-person, or both |
| Booking approach (first release) | Preferred-time requests, validated against weekly hours |
| Session completion | Both student and tutor confirmation |
| Disputed or unconfirmed sessions | Excluded from payouts until resolved |
| Tutor cancellation of a confirmed lesson | Administrative review |
| Tutor payouts | Planned monthly payouts, recorded in the first release |
| Online sessions | External meeting links; no built-in video |

## 8.1 Commission Calculation

UpLift retains 10% of each eligible completed session.

| Description | Amount |
|---|---:|
| Session price | 1,000 ETB |
| UpLift commission | 100 ETB |
| Tutor earnings | 900 ETB |

Commission calculations are performed only by the backend. Rounding to whole ETB is to be confirmed. Payment-processing fees and tax treatment of the tutor share are not yet modelled.

## 8.2 Cancellation and Refunds

- More than 48 hours before the session: eligible for a full refund request.
- Within 48 hours: administrative review is required.
- After the session starts: the lesson can no longer be cancelled in the app. Any problem with the lesson is handled by an administrator.
- Within 48 hours (exactly 48 hours counts as within): the student's cancellation does not cancel the booking; it is flagged for administrative review and nobody is refunded automatically.
- Tutor cancellation after an accepted and paid booking: administrative review is required.
- Before payment: no charge.

Refund decisions and actual refund processing are recorded separately. In the first release a person processes refunds manually and records the outcome. Users are told refunds are requested and reviewed, not instant.

## 8.3 Booking Deadlines

- Tutors have 24 hours to accept or reject booking requests.
- Unanswered booking requests expire.
- Students have 60 minutes after tutor acceptance to complete payment.
- Unpaid bookings expire after the payment deadline.

The backend enforces these deadlines when an action is taken, and a scheduled job runs every 5 minutes to expire overdue bookings. An accepted booking also expires if the lesson start time arrives before payment.

## 8.4 Chapa: what is verified

For the first release, Chapa is used in **test (sandbox) mode only**. No real money moves, and the app shows a "Test payment" notice on the payment screen. Live payments are postponed (Section 11).

The items below are based on third-party integration guides and must be confirmed in Chapa's own documentation (task UP-05).

| Item | Status |
|---|---|
| Hosted checkout and server-side verification | Documented as supported |
| Signed webhooks | Documented as supported; headers to be confirmed |
| Settlement timing and fees | **Not verified** |
| Holding funds until a lesson is completed | **Not verified** |
| Tutor payout through Chapa (Transfers, subaccounts) | **Not verified** |
| Refund through an API | **Not verified** |

---

# 9. Project Structure

The GitHub repository follows this structure:

```text
uplift-app/
│
├── admin/                 # Next.js admin web application
│   └── src/ (app, components, lib, services, types)
│
├── mobile/                # Flutter mobile application
│   └── lib/ (core, shared, routing, features)
│
├── supabase/
│   ├── migrations/
│   ├── functions/         # chapa-initialize, chapa-webhook, chapa-reconcile, shared code
│   ├── tests/
│   └── seed.sql
│
├── docs/
│   ├── SDA.md
│   ├── database.md, api.md, booking-state-machine.md
│   ├── payments.md, payments-open-questions.md
│   ├── runbooks.md, security-checklist.md, test-plan.md
│   └── admin-setup.md
│
├── README.md
├── CONTRIBUTING.md
└── .gitignore
```

The mobile application uses feature-based organization; each feature folder has one owner. The admin application separates pages, components, and services. Database changes are tracked through migrations and merged by one person to keep ordering clean.

---

# 10. Open Decisions and External Dependencies

1. **Chapa payouts:** Verify whether the monthly tutor payout model is supported. *Open.*
2. **Payment settlement:** Confirm settlement and fund-distribution requirements with Chapa and applicable Ethiopian regulations. *Open.*
3. **Refund API:** Confirm whether refunds can be processed through Chapa. *Open.*
4. **Cancellation within 48 hours:** Define detailed administrative refund criteria. *Open.*
5. **Tutor verification:** Resolved for the first release: degree certificate, teaching certificate, ID document, years of experience.
6. **Admin technology:** Resolved: Next.js.
7. **Session disputes:** Partly resolved: cancellations that need review are flagged (built). **Still to build:** flagging confirmed lessons that one or both sides never confirm, and excluding them from payouts. The resolution process is still to be defined.
8. **Email confirmation on sign-up:** Resolved for the first release: left off for the demo.
9. **Fees and taxes:** Decide how payment-processing fees and taxes affect the tutor's 90% share.
10. **Lesson price model:** Confirm with the team that the price is the tutor's hourly rate multiplied by the lesson length, rounded to two decimals. *Open.*
11. **Admin handling of flagged bookings:** Define what an admin can do with a booking flagged for review (approve the cancellation, refuse it, open a dispute). *Open.*

These items must not be treated as confirmed technical capabilities until verified.

---

# 11. Postponed Features (not in the first release)

- Built-in video conferencing and advanced recommendation algorithms.
- Subscription plans.
- Published availability slots booking.
- Push notifications and lesson reminders; email notifications.
- Report and block between users, and a full dispute workflow with support tickets.
- Lesson notes and learning progress.
- Admin overview analytics, reports, audit log screen, subjects management and settings screens.
- Language switching and message search.
- Automated tutor payouts and automated refunds.
- Live Chapa payments (needs live merchant approval and a decision on fees and taxes).
- iOS release. The first release targets Android and is presented as an installable APK.

---

# Conclusion

UpLift adopts a Modular Monolithic Architecture with a Client-Server structure and Supabase as its Backend-as-a-Service platform.

Flutter provides the mobile application for students and tutors, while a separate, minimal web dashboard provides administrative oversight.

This SDA establishes the system architecture, major components, database direction, security requirements, workflows, and confirmed business rules for the first release. It serves as the architectural reference for the development team. Significant changes must be discussed, approved, and reflected in an updated document version.

**End of SDA — Version 1.1**