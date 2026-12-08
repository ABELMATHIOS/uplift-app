
# UpLift

## Target Platforms

UpLift is scoped for **Android** and **iOS** mobile devices:

- **Android:** Supported on Windows, macOS, and Linux via Android Studio (SDK + emulator) or a physical Android device with USB debugging enabled.
- **iOS:** Requires **macOS** with **Xcode** installed (and CocoaPods for native iOS plugins) to build and run on an iOS Simulator or iPhone.

UpLift is a tutoring mobile application built with **Flutter** and **Supabase**, guided by the team's Figma design system and shared `AppTheme` tokens.

## Repository Structure

```text
uplift-app/
├── mobile/                  # Flutter application
│   ├── lib/
│   │   ├── theme/
│   │   │   └── app_theme.dart
│   │   └── main.dart
│   └── pubspec.yaml
├── supabase/
│   └── schema.sql           # Core database schema (profiles, tutor_profiles, bookings, messages, reviews)
└── README.md

```

## Installing Flutter & Dart

Flutter includes the Dart SDK, so installing the Flutter SDK gives you both `flutter` and `dart` commands.

1. **Download and extract the Flutter SDK:**
* Download a stable Flutter SDK release for your operating system and extract it to a clean directory path without spaces or special characters (for example, `C:\flutter` or `~/development/flutter`).


2. **Add Flutter and Dart to `PATH`:**
* **Windows (PowerShell / CMD / Git Bash):** Add `<your-flutter-sdk-path>\bin` to your user or system **Environment Variables → Path**, then restart your terminal and editor.
* **macOS / Linux:** Add `export PATH="$PATH:<your-flutter-sdk-path>/bin"` to your shell configuration (`~/.zshrc` or `~/.bashrc`) and reload it (`source ~/.zshrc` or `source ~/.bashrc`).


3. **Enable Windows Developer Mode (Windows Users):**
* Flutter plugins on Windows typically require symlink support.
* Open Developer Settings (`start ms-settings:developers` in PowerShell/CMD, or `cmd //c start ms-settings:developers` in Git Bash) and switch **Developer Mode** **On**.


4. **Verify installation:**
```bash
flutter --version
dart --version
flutter doctor

```


Resolve any critical issues flagged by `flutter doctor` (such as Android SDK, emulator, or IDE setup).

## Running & Testing on Android

You can view and test how the app looks and behaves using either an **Android Studio emulator** or a **physical Android phone** (or both):

* **Android Studio (SDK + Emulator):** Install Android Studio to get the Android SDK tools and create a virtual phone in **Device Manager** to preview layouts, `AppTheme` styling, and UI states on screen without needing a cable.
* **Physical Android Phone:** Enable **USB debugging** in your phone's Developer Options, connect it via USB, authorize your computer on the phone, and run `flutter run` (often lighter on RAM and CPU than running an emulator).

Run `flutter devices` in your terminal to check connected devices/emulators before running `flutter run`.

## Local Project Setup

1. **Clone the repository:**
```bash
git clone https://github.com/ABELMATHIOS/uplift-app.git
cd uplift-app

```


2. **Install dependencies and run static analysis:**
```bash
cd mobile
flutter pub get
flutter analyze

```


3. **Apply the Supabase database schema:**
* Open your shared Supabase project's **SQL Editor**.
* Paste and run `supabase/schema.sql`.
* Confirm `profiles`, `tutor_profiles`, `bookings`, `messages`, and `reviews` are present in the **Table Editor**.



## Architecture & Core Rules

* **Theme & Design System:** Use `AppTheme.lightTheme` and `AppColors` from `mobile/lib/theme/app_theme.dart` together with the Figma design reference rather than hard-coding one-off colors or font sizes across screens.
* **Data & Auth:** Flutter connects directly to Supabase for authentication, user and tutor profiles, bookings, messages, and reviews.
* **8-State Booking Lifecycle:** Track bookings across `pending`, `accepted`, `verifying`, `confirmed`, `rejected`, `expired`, `cancelled`, and `disputed`. Do not mark a payment as `confirmed` until server/verification confirmation succeeds.
* **Shared Error & Network Rules:**
* Display clear field validation errors (such as invalid credentials or an already-used email) under the relevant field after input/blur.
* Display an offline banner or full-screen error with a **Retry** action when network or server requests fail.
* Handle taken booking slots and in-progress `verifying` payment states explicitly.
* Keep out-of-scope v1 items (such as full automated refunds, rescheduling, or complex dispute workflows) clearly scoped rather than half-built.



## Team Ownership & Git Workflow

* **Abel:** Repo setup, `AppTheme`, shared UI/network states, and navigation foundation.
* **Segni:** Supabase schema/RLS, authentication, and profile / account status flows.
* **Siraj:** Tutor discovery, search/filters, tutor details, and tutor schedule/request views.
* **Liul:** Booking creation, student bookings list, and 8-state booking transitions.
* **Gersam:** Payment initiation/verification (`verifying` to `confirmed`), booking messages, and session reviews.

### Branch & PR Workflow

1. Sync with `main` before starting a new task:
```bash
git checkout main
git pull origin main

```


2. Create a feature branch:
```bash
git checkout -b feat/<your-name>-<short-task>

```


3. Run `flutter analyze` before committing, push your branch, and open a Pull Request to `main`.

```

*Verification:* Save this into `uplift-app/README.md`, run `git status` in your terminal to confirm `README.md` is in the repository root, and inspect the rendered file on GitHub after pushing.

```