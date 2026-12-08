# UpLift
# Software Design and Architecture (SDA)

| Document Information | Details |
|---|---|
| Project | UpLift |
| Document Version | 1.0 |
| Status | Proposed — Pending Team Approval |
| Architecture | Modular Monolithic |
| System Structure | Client-Server |
| Mobile Application | Flutter (Dart) |
| Backend Platform | Supabase |
| Database | PostgreSQL |
| Admin Dashboard | Next.js (proposed) |
| Payment Provider | Chapa |

---

# 1. Introduction

## 1.1 Project Overview

UpLift is a tutoring marketplace that connects students with tutors. Students can discover tutors, request tutoring sessions, make payments, and review their learning experiences.

Tutors can register, submit applications for approval, manage their profiles and availability, respond to booking requests, and track their earnings.

Administrators manage the platform through a separate web dashboard.

The system consists of:
- A mobile application for students and tutors.
- A web dashboard for administrators.
- A shared backend infrastructure.

## 1.2 Objectives

- Connect students with qualified tutors.
- Support online and in-person tutoring.
- Provide a reliable booking and payment process.
- Allow tutors to manage availability and earnings.
- Provide administrative control over platform operations.
- Protect user information and transactions.

## 1.3 Project Scope

**Included in Version 1:**
- Registration and authentication.
- Tutor application and approval.
- Tutor profiles and subject management.
- Tutor discovery and filtering.
- Availability and booking management.
- Chapa payment integration.
- Session management.
- Tutor earnings and payout records.
- Messaging and reviews.
- Administrative management.
- Refund and dispute handling.

**Outside the initial scope:**
- Built-in video conferencing.
- Advanced recommendation algorithms.
- Subscription plans.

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
| Next.js (proposed) | Admin dashboard |
| Chapa | Payment processing |
| GitHub | Version control and collaboration |

Supabase is selected to provide managed backend services, reducing the need to develop and maintain a traditional backend infrastructure.

---

# 3. System Architecture

## 3.1 Architectural Style

UpLift adopts a **Modular Monolithic Architecture** with a **Client-Server structure**.

The system uses Supabase as its Backend-as-a-Service platform.

The application is organized into logical modules with separate responsibilities rather than independent microservices.

This approach is appropriate for the project's initial scope because it provides clear separation of functionality without introducing the deployment and communication complexity of microservices.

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

The application is organized into the following logical modules:

| Module | Responsibility |
|---|---|
| Authentication | Registration and login |
| User Management | Profiles and account status |
| Tutor Management | Tutor applications and approval |
| Tutor Discovery | Search and tutor profiles |
| Availability | Tutor schedules |
| Booking | Booking requests and status |
| Payment | Payment initiation and verification |
| Session Management | Session tracking and completion |
| Earnings | Commission and tutor earnings |
| Messaging | Student-tutor communication |
| Reviews | Ratings and feedback |
| Administration | Platform management |

These are logical modules, not separate microservices.

---

# 4. System Components and User Roles

## 4.1 Mobile Application

The Flutter application serves students and tutors.

**Student features:**
- Registration and login.
- Tutor discovery and search.
- Tutor profile viewing.
- Booking requests.
- Payment.
- Messaging.
- Session confirmation.
- Reviews and booking history.

**Tutor features:**
- Registration and application submission.
- Profile and subject management.
- Availability management.
- Booking acceptance and rejection.
- Messaging.
- Session management.
- Earnings and payout history.

## 4.2 Admin Dashboard

The web dashboard allows administrators to:
- Approve or reject tutor applications.
- Manage user accounts.
- Monitor bookings and payments.
- Review refund requests.
- Resolve disputes.
- Monitor platform activity.

## 4.3 User Roles and Approval

UpLift has three roles:

| Role | Approval Requirement |
|---|---|
| Student | No manual admin approval |
| Tutor | Admin approval required |
| Administrator | Securely provisioned |

Students can access the platform after completing required registration and verification.

Tutors must be approved before appearing in student searches or receiving bookings.

Users cannot grant themselves administrator privileges.

---

# 5. Core System Workflows

## 5.1 Registration and Tutor Approval

**Student:** Registers, completes required verification, and accesses student features.

**Tutor:** Registers, submits an application, waits for administrator review, and gains tutor access after approval.

Tutor application status and account status are managed separately.

## 5.2 Tutor Discovery

Students can search and filter tutors by:
- Subject.
- Teaching method.
- Price range.
- Rating.
- Availability.

Only approved and active tutors appear in public searches.

Tutors select one of three teaching methods:
- Online.
- In-person.
- Both.

Students can select only the teaching methods supported by the tutor.

## 5.3 Booking Workflow

UpLift supports two booking approaches:

1. **Published Availability:** Tutors publish available slots, and students select a suitable slot.
2. **Preferred-Time Request:** Students propose a date and time, and tutors review the request.

Both approaches use the same booking system.

```text
Student Selects Tutor
        |
Selects Slot or Proposes Time
        |
Submits Booking Request
        |
Tutor Reviews Request
        |
   +----+----+
   |         |
 Accept    Reject
   |
Student Makes Payment
   |
Backend Verifies Payment
   |
Booking Confirmed
```

The system must prevent conflicting reservations.

## 5.4 Session Workflow

- Confirmed bookings create session records.
- Online sessions use external meeting links.
- In-person sessions use an agreed location.
- Both student and tutor must confirm session completion.
- Missing or conflicting confirmations can be referred to an administrator.

## 5.5 Payment Workflow

1. Tutor accepts a booking.
2. Student receives a payment request.
3. Student pays through Chapa.
4. Backend verifies payment.
5. Booking becomes confirmed.
6. Both parties confirm session completion.
7. Eligible tutor earnings are recorded.
8. Monthly payout records are prepared.

Payment, booking, session, earnings, and payout statuses remain separate.

---

# 6. Database Design

UpLift uses PostgreSQL through Supabase.

The database follows a relational model using UUID identifiers, foreign keys, constraints, and indexes.

## 6.1 Main Entities

| Entity | Purpose |
|---|---|
| profiles | General user information |
| tutor_profiles | Tutor information and approval status |
| subjects | Tutoring subjects |
| tutor_subjects | Tutor-subject relationships |
| availability_slots | Tutor availability |
| bookings | Booking requests and schedules |
| payments | Payment records |
| payment_attempts | Individual payment attempts |
| sessions | Tutoring sessions |
| tutor_earnings | Earnings and commission records |
| tutor_payouts | Monthly payout records |
| payout_items | Earnings included in payouts |
| refunds | Refund requests and processing |
| messages | Communication |
| reviews | Student feedback |
| disputes | Cases requiring admin review |

## 6.2 Main Relationships

- A user has one general profile.
- A tutor has a tutor profile.
- Tutors can teach multiple subjects.
- Tutors can publish multiple availability slots.
- Students can create multiple bookings.
- Tutors can receive multiple bookings.
- Bookings can have payment attempts.
- Confirmed bookings have associated sessions.
- Eligible completed sessions generate tutor earnings.
- Payouts contain eligible earning records.
- Eligible completed sessions can receive reviews.

The detailed table columns, constraints, and relationships will be maintained in the database design and Supabase migrations.

---

# 7. Security Architecture

Security is enforced through Supabase Auth, PostgreSQL, RLS, and secure server-side operations.

## 7.1 Authentication and Authorization

- Supabase Auth manages user authentication.
- User roles determine permitted operations.
- Users cannot change their own roles to administrator.
- Tutors cannot approve their own applications.
- Administrative operations require backend authorization.

## 7.2 Row Level Security

RLS must be enabled on tables exposed through the Supabase API.

Examples:
- Students access their own bookings.
- Tutors access bookings assigned to them.
- Users update only permitted profile information.
- Conversations are accessible only to their participants.
- Administrative access is restricted to authorized administrators.

## 7.3 Data and Payment Security

- Payment initiation and verification happen server-side.
- Webhook events must be validated.
- Duplicate payment notifications must not create duplicate records.
- Chapa secret credentials must never be exposed in client applications.
- Supabase service-role credentials must never be exposed in the mobile application or browser.
- Private tutor verification documents must use restricted storage access.

---

# 8. Confirmed Business Rules

The following business decisions are confirmed and serve as the source of truth for implementation.

| Business Rule | Decision |
|---|---|
| Platform commission | 10% |
| Tutor share | 90% |
| Full-refund eligibility | Cancellation more than 48 hours before session |
| Tutor response deadline | 24 hours |
| Student payment deadline | 60 minutes after tutor acceptance |
| Student manual approval | Not required |
| Tutor approval | Required |
| Teaching methods | Online, in-person, or both |
| Booking approaches | Published availability and preferred-time requests |
| Session completion | Both student and tutor confirmation |
| Tutor cancellation | Administrative review |
| Tutor payouts | Planned monthly payouts |

## 8.1 Commission Calculation

UpLift retains 10% of each eligible completed session.

Example:

| Description | Amount |
|---|---:|
| Session price | 1,000 ETB |
| UpLift commission | 100 ETB |
| Tutor earnings | 900 ETB |

Commission calculations must be performed by the backend.

## 8.2 Cancellation and Refunds

- More than 48 hours before the session: eligible for a full refund.
- Within 48 hours: administrative review is required.
- After the session starts: administrative review is required.
- Tutor cancellation after an accepted and paid booking: administrative review is required.

Refund decisions and actual refund processing must be recorded separately.

## 8.3 Booking Deadlines

- Tutors have 24 hours to accept or reject booking requests.
- Unanswered booking requests expire.
- Students have 60 minutes after tutor acceptance to complete payment.
- Unpaid bookings expire after the payment deadline.

The backend must enforce these deadlines.

---

# 9. Project Structure

The initial GitHub repository follows this structure:

```text
uplift-app/
│
├── admin/
│   └── # Admin web application
│
├── mobile/
│   └── # Flutter mobile application
│
├── supabase/
│   ├── migrations/
│   ├── functions/
│   └── seed.sql
│
├── docs/
│   └── SDA.md
│
├── README.md
└── .gitignore
```

The mobile application will use feature-based organization. The admin application will separate pages, components, and services. Database changes will be tracked through migrations.

---

# 10. Open Decisions and External Dependencies

The following items require further confirmation before implementation:

1. **Chapa payouts:** Verify whether the proposed monthly tutor payout model is supported.
2. **Payment settlement:** Confirm settlement and fund-distribution requirements with Chapa and applicable Ethiopian regulations.
3. **Cancellation within 48 hours:** Define detailed administrative refund criteria.
4. **Tutor verification:** Finalize required application information and documents.
5. **Admin technology:** Confirm Next.js as the final dashboard framework.
6. **Session disputes:** Define the process for missing or conflicting completion confirmations.

These items must not be treated as confirmed technical capabilities until verified.

---

# Conclusion

UpLift adopts a Modular Monolithic Architecture with a Client-Server structure and Supabase as its Backend-as-a-Service platform.

Flutter provides the mobile application for students and tutors, while a separate web dashboard provides administrative functionality.

This SDA establishes the system architecture, major components, database direction, security requirements, workflows, and confirmed business rules for Version 1.

It serves as the architectural reference for the development team. Significant changes must be discussed, approved, and reflected in an updated document version.

**End of SDA — Version 1.0**