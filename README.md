# UpLift – Tutor Marketplace

UpLift is a tutoring marketplace application that connects students with tutors. It helps students discover tutors, arrange learning sessions, and manage bookings and payments through one platform.

The project is being developed as a team software engineering project.

## 1. Target Platforms

UpLift is initially designed for Android and iOS mobile devices.

- **Android:** Development is supported on Windows, macOS, and Linux using Android Studio or a physical Android device.
- **iOS:** Building and running the iOS application requires macOS with Xcode installed.

The administrator dashboard will be developed separately as a web application.

## 2. Key Features

### Students
- Create and manage an account.
- Browse and search for tutors.
- View tutor profiles and teaching availability.
- Request tutoring sessions.
- Make payments and manage bookings.
- Review completed sessions.

### Tutors
- Register and submit a tutor application.
- Manage their profile and teaching subjects.
- Set teaching availability and methods.
- Accept or reject booking requests.
- Track sessions and earnings.

### Administrators
- Review and approve tutor applications.
- Manage users and platform activities.
- Handle refund requests and disputes.
- Monitor bookings and payments.

## 3. Technology Stack

| Component | Technology |
|---|---|
| Mobile Application | Flutter (Dart) |
| Backend Platform | Supabase |
| Database | PostgreSQL |
| Authentication | Supabase Auth |
| File Storage | Supabase Storage |
| Payment Integration | Chapa |
| Admin Dashboard | Web application (technology to be finalized) |

## 4. Repository Structure

```text
uplift-app/
├── admin/                  # Administrator web application
├── mobile/                 # Flutter mobile application
│   ├── lib/
│   │   ├── theme/
│   │   │   └── app_theme.dart
│   │   └── main.dart
│   └── pubspec.yaml
├── supabase/               # Backend and database configuration
├── docs/                   # Project documentation
│   └── SDA.md
└── README.md
```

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

To build and run the application on Android:

1. Install [Android Studio](https://developer.android.com/studio).
2. Install the Android SDK and required SDK tools.
3. Configure an Android emulator through Android Studio's Device Manager, or connect a physical Android phone.
4. If using a physical phone, enable USB debugging and authorize your computer.

Check available devices:

```bash
flutter devices
```

### 5.3 iOS Development Setup

For iOS development:

1. Use a Mac computer.
2. Install [Xcode](https://developer.apple.com/xcode/).
3. Install CocoaPods if required by the project's native plugins.
4. Configure an iOS Simulator or connect an iPhone.

Windows and Linux users can develop the Flutter application for Android, but cannot build the iOS application locally.

## 6. Local Project Setup

### Step 1: Clone the Repository

```bash
git clone https://github.com/ABELMATHIOS/uplift-app.git
```

Enter the project directory:

```bash
cd uplift-app
```

### Step 2: Open the Mobile Application

```bash
cd mobile
```

### Step 3: Install Dependencies

```bash
flutter pub get
```

### Step 4: Check the Project

Run Flutter's static analysis:

```bash
flutter analyze
```

Resolve any issues before contributing changes.

### Step 5: Run the Application

Make sure an emulator or physical device is connected, then run:

```bash
flutter run
```

## 7. Development Guidelines

### Theme and Design System

Use the shared theme and styling definitions in:

```text
mobile/lib/theme/app_theme.dart
```

Use the shared `AppTheme` and `AppColors` instead of introducing unrelated colors and styling throughout the application.

Follow the team's agreed Figma design reference when implementing screens.

### Code Quality

- Keep code organized and readable.
- Use meaningful names for files, classes, and variables.
- Avoid duplicating existing functionality.
- Run `flutter analyze` before submitting changes.
- Follow the agreed project architecture and SDA.

## 8. Git and Contribution Workflow

All team members should follow the same Git workflow when contributing.

### Step 1: Update Your Local Main Branch

```bash
git checkout main
git pull origin main
```

### Step 2: Create a Feature Branch

Create a separate branch for each assigned task.

```bash
git checkout -b feat/<your-name>-<short-task>
```

Example:

```bash
git checkout -b feat/abel-mobile-navigation
```

### Step 3: Implement Your Task

Work only on the feature or issue assigned to you.

### Step 4: Check Your Changes

For Flutter changes:

```bash
flutter analyze
```

### Step 5: Commit and Push

```bash
git add .
git commit -m "feat: describe your changes"
git push -u origin feat/<your-name>-<short-task>
```

### Step 6: Open a Pull Request

- Open a Pull Request targeting `main`.
- Link the related GitHub Issue.
- Explain what you implemented.
- Wait for review before merging.

Do not push unfinished work directly to `main`.

## 9. Team Members

- Siraj
- Liul
- Segni
- Gersam
- Abel

Individual responsibilities and assigned tasks will be managed through GitHub Issues.

## 10. Project Documentation

For the detailed system design, architecture, database planning, workflows, and business rules, see:

- [Software Design and Architecture (SDA)](docs/SDA.md)

## 11. Project Status

**Current stage:** Initial repository setup and team planning.

Installation and development instructions will be updated as the project configuration and features are implemented.

---

Developed as a team software engineering project.