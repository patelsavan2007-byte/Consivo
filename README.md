# Consivo

A production-ready Flutter habit tracker with Firebase Authentication, Cloud Firestore sync, and local reminders.

## Features

- Email/password and Google Sign-In
- Real-time habit sync across devices (Firestore offline cache)
- Yes/No and measurable habits
- Home dashboard with streaks, filters, and daily progress
- Habits grid (5-day history)
- Per-habit analytics (charts, calendar heatmap)
- Global analytics and GitHub-style heatmap
- Monthly history calendar
- Profile, achievements, and settings
- Local notification reminders

## Setup

1. Install [Flutter](https://flutter.dev) (stable channel).
2. Configure Firebase — see [FIREBASE_SETUP.md](FIREBASE_SETUP.md).
3. Run:

```bash
flutter pub get
flutter run
```

## Project structure

```
lib/
  core/           # Theme, utils, shared widgets
  features/       # Auth, habits, analytics, history, profile, shell
  services/       # Auth, Firestore, notifications
  firebase_options.dart
```

## Tech stack

Flutter · Firebase Auth · Cloud Firestore · Riverpod · fl_chart · Google Fonts (Inter)
