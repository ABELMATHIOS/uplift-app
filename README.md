# UpLift – Tutor Marketplace

UpLift is a tutoring marketplace application that connects students with tutors. It helps students discover tutors, arrange learning sessions, and manage bookings and payments through one platform.

The project is being developed as a team software engineering project.

## 1. Target Platforms

UpLift's first release targets **Android**. It is presented as an installable Android APK.

- **Android:** Development is supported on Windows, macOS, and Linux using Android Studio or a physical Android device.
- **iOS:** The Flutter code is cross-platform, but building and running the iOS application requires macOS with Xcode. An iOS release is not part of the first release.

The administrator dashboard is a separate web application.

## 2. Key Features

### Students
- Create and manage an account.
- Browse, search and filter tutors.
- View tutor profiles and teaching availability.
- Request tutoring sessions (online or in person, where the tutor offers it).
- Pay through Chapa and manage bookings, including cancellation with the refund rules.
- Message a tutor you have a booking with.
- Review completed sessions.

### Tutors
- Register and submit a tutor application with documents.
- Manage their profile, teaching subjects and teaching method.
- Set weekly availability.
- Accept or reject booking requests.
- Confirm completed lessons and request cancellation of a confirmed lesson.
- Track earnings and payout status.

### Administrators
- Review and approve or reject tutor applications.
- View users, and suspend or reactivate accounts.
- Monitor bookings and payments (view only).

### Not in the first release
Published time slots, report and block, a full dispute and refund workflow, push notifications, lesson notes, extra admin pages, automatic payouts, live payments, and iOS. See Section 11 of `docs/SDA.md` (Postponed Features) for the full list.

**Payments:** Chapa is used in **test (sandbox) mode only**. No real money moves.

## 3. Technology Stack

| Component | Technology |
|---|---|
| Mobile Application | Flutter (Dart) |
| Backend Platform | Supabase |
| Database | PostgreSQL |
| Authentication | Supabase Auth |
| File Storage | Supabase Storage |
| Server-side logic | Supabase Edge Functions and Postgres functions |
| Payment Integration | Chapa (test mode) |
| Admin Dashboard | Next.js (web application) |

## 4. Repository Structure

```text
uplift-app/
├── admin/                  # Administrator web application (Next.js)
├── mobile/                 # Flutter mobile application
│   ├── lib/
│   │   ├── core/           # config, Supabase client, errors, utilities
│   │   ├── shared/         # reusable widgets and models (shared UI kit)
│   │   ├── routing/        # routes and role/status guards
│   │   ├── features/       # one folder per feature, each with one owner
│   │   ├── theme/
│   │   │   └── app_theme.dart
│   │   └── main.dart
│   └── pubspec.yaml
├── supabase/               # Backend and database
│   ├── migrations/
│   ├── functions/          # Edge Functions (Chapa)
│   ├── tests/
│   └── seed.sql
├── docs/                   # Project documentation
│   └── SDA.md
└── README.md
```

Folders are added as the matching issues are completed.

## 5. Development Environment Setup

### 5.1 Install Flutter and Dart

Flutter includes the Dart SDK, so installing Flutter provides both `flutter` and `dart` commands.

1. Download the stable Flutter SDK from the [official Flutter installation guide](https://docs.flutter.dev/get-started/install).
2. Extract the SDK into a suitable directory.
   - Windows example: `C:\flutter`
   - macOS/Linux example: `~/development/flutter`
3. Add the Flutter SDK's `bin` directory to your system PATH.
4. Restart your terminal and code editor.

Verify the installation:

```bash
flutter --version
dart --version
flutter doctor
```

Resolve the important issues reported by `flutter doctor` before starting development.

### 5.2 Android Development Setup

1. Install [Android Studio](https://developer.android.com/studio).
2. Install the Android SDK and required SDK tools.
3. Configure an Android emulator through Android Studio's Device Manager, or connect a physical Android phone.
4. If using a physical phone, enable USB debugging and authorize your computer.

Check available devices:

```bash
flutter devices
```

### 5.3 iOS Development Setup (optional)

1. Use a Mac computer.
2. Install [Xcode](https://developer.apple.com/xcode/).
3. Install CocoaPods if required by the project's native plugins.
4. Configure an iOS Simulator or connect an iPhone.

Windows and Linux users can develop the Flutter application for Android, but cannot build the iOS application locally.

### 5.4 Tools for the admin dashboard and backend

- **Node.js (LTS)** for the admin dashboard.
- **Docker Desktop** and the **Supabase CLI** to run Supabase locally. See the [Supabase CLI guide](https://supabase.com/docs/guides/local-development).

## 6. Local Project Setup

### Step 1: Clone the Repository

```bash
git clone https://github.com/ABELMATHIOS/uplift-app.git
cd uplift-app
```

### Step 2: Start the local backend (once the schema exists)

```bash
cd supabase
supabase start
supabase db reset    # applies all migrations and seed data
```

`supabase start` prints a local API URL and an anon key. Use these in the next steps. Run `supabase db reset` after pulling new migrations.

### Step 3: Run the mobile app

```bash
cd mobile
flutter pub get
flutter analyze
flutter run --dart-define=SUPABASE_URL=<url> --dart-define=SUPABASE_ANON_KEY=<anon key>
```

Make sure an emulator or physical device is connected first. On an Android emulator, `localhost` is reached at `10.0.2.2`, so use `http://10.0.2.2:54321` for the local Supabase URL.

### Step 4: Run the admin dashboard (once it exists)

```bash
cd admin
npm install
cp .env.example .env.local    # fill in the public Supabase URL and anon key
npm run dev
```

### Environment variables

- Copy each app's `.env.example` and fill in your own values. Never commit real values.
- **Allowed in apps:** the Supabase URL and the **anon** key only.
- **Never in any app, repo or log:** the Supabase **service-role** key, the Chapa secret key, or any webhook secret. These live only in Supabase secrets (`supabase secrets set`).

## 7. Development Guidelines

### Theme and Design System

Use the shared theme and styling definitions in:

```text
mobile/lib/theme/app_theme.dart
```

Use the shared `AppTheme` and `AppColors`, and the shared widgets in `mobile/lib/shared/`, instead of introducing unrelated colors, styling or one-off widgets.

Follow the design shown in the issue's **Design** section (Figma and Stitch frames, by name).

### Order of authority

1. The GitHub **issue** you are working on.
2. `docs/SDA.md` (architecture and business rules).
3. The designs.

If they disagree, the issue wins. Ask in the issue if something is unclear.

### Code Quality

- Keep code organized and readable.
- Use meaningful names for files, classes, and variables.
- Avoid duplicating existing functionality.
- Show loading, error and empty states on every screen.
- Run `flutter analyze` and `flutter test` before submitting changes.
- Follow the agreed project architecture and SDA.

### Database changes

- Every change is a new migration in `supabase/migrations/`. Never edit a migration that is already merged.
- Run `supabase db reset` before opening a pull request that adds a migration.
- Only Abel merges migrations and Edge Functions, so the order stays clean.
- Tables must have Row Level Security enabled. Booking, payment, refund, earnings and payout data is changed only through the backend functions, never directly from an app.

## 8. Git and Contribution Workflow

All team members should follow the same Git workflow when contributing.

### Step 1: Update Your Local Main Branch

```bash
git checkout main
git pull origin main
```

### Step 2: Create a Feature Branch

Create a separate branch for each assigned issue, named with the issue code from its title.

```bash
git checkout -b feature/UP-<number>-<short-task>
```

Example:

```bash
git checkout -b feature/UP-06-auth-flows
```

### Step 3: Implement Your Task

Work only on the issue assigned to you.

### Step 4: Check Your Changes

```bash
flutter analyze
flutter test
```

### Step 5: Commit and Push

Add the files you changed, and check `git status` first so you never commit secrets or build output.

```bash
git add <files>
git commit -m "feat(UP-06): short description"
git push -u origin feature/UP-<number>-<short-task>
```

### Step 6: Open a Pull Request

- Open a Pull Request targeting `main`.
- Link the related GitHub Issue.
- Explain what you implemented and add screenshots for screens.
- Wait for review before merging.

Review pairs: Segni and Liul review each other's Flutter work, Gersam reviews Siraj's Flutter screens, Siraj reviews Gersam's admin work, and Abel reviews all SQL migrations and Edge Functions.

Do not push unfinished work directly to `main`.

## 9. Team Members and Areas

| Member | Main areas |
|---|---|
| Abel | Repository, database schema and RLS, booking backend, security, documentation, release |
| Siraj | Chapa payments, hosted demo environment, earnings and payouts, end-to-end tests |
| Liul | Tutor app: application, profile, availability, requests, lessons; messaging |
| Segni | Student app: discovery, booking, cancellation, profile, reviews |
| Gersam | Flutter foundation and UI kit, authentication, admin dashboard, notifications |

Individual tasks are managed through GitHub Issues (UP-01 to UP-37) and the six weekly milestones.

## 10. Project Documentation

- [Software Design and Architecture (SDA)](docs/SDA.md)
- Added as the project progresses: `docs/database.md`, `docs/api.md`, `docs/booking-state-machine.md`, `docs/payments.md`, `docs/payments-open-questions.md`, `docs/runbooks.md`, `docs/deployment.md`, `docs/security-checklist.md`, `docs/test-plan.md`.

## 11. Project Status

**Current stage:** Implementation (six-week plan ending 24 January 2027).

| Week | Focus | Due |
|---|---|---|
| 1 Foundation | Repo, Flutter skeleton, UI kit, schema, Chapa test | 20 Dec 2026 |
| 2 Profiles & Discovery | Auth, RLS, tutor application and profile, discovery, admin shell | 27 Dec 2026 |
| 3 Booking System | Booking backend and screens, availability, admin approvals, first APK | 3 Jan 2027 |
| 4 Admin & Payments | Webhook, payment screens, admin payments, notifications, cancellation | 10 Jan 2027 |
| 5 Messaging & Reviews | Earnings, messaging, reviews (feature freeze) | 17 Jan 2027 |
| 6 Testing & Final Delivery | Testing, security checks, documentation, release build | 24 Jan 2027 |

### Known limitations
Chapa runs in test mode only; refunds and tutor payouts are recorded and processed by hand; some Chapa capabilities are not yet verified (see `docs/payments-open-questions.md` once written).

---

Developed as a team software engineering project.