# Consivo — Firebase setup

## 1. Create a Firebase project

1. Open [Firebase Console](https://console.firebase.google.com/).
2. Create a project named **Consivo** (or use an existing project).
3. Enable **Authentication** → Email/Password and **Google**.
4. Create a **Cloud Firestore** database (start in production mode, then add rules below).

## 2. Register apps

| Platform | Package / bundle ID |
|----------|---------------------|
| Android  | `com.example.habit_tracker` |
| iOS      | `com.example.habitTracker` |
| Web      | (optional) |

For **Google Sign-In on Android**, add your debug SHA-1:

```bash
cd android && ./gradlew signingReport
```

Add the SHA-1 in Firebase → Project settings → Your apps → Android.

## 3. FlutterFire CLI (recommended)

```bash
dart pub global activate flutterfire_cli
# Add Pub cache bin to PATH if needed (Windows):
# %LOCALAPPDATA%\Pub\Cache\bin

flutterfire configure
```

This overwrites:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

## 4. Firestore security rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      match /habits/{habitId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
      match /logs/{logId} {
        allow read, write: if request.auth != null && request.auth.uid == userId;
      }
    }
  }
}
```

## 5. Firestore indexes

Composite indexes may be requested at runtime when queries fail — follow the link in the error log to create them in the console.

## 6. Collections schema

```
users/{userId}
  name, email, photoUrl, createdAt, totalCompleted, longestStreak

users/{userId}/habits/{habitId}
  name, icon, color, type, unit, targetValue, frequency,
  reminderTime, createdAt, isActive, currentStreak, bestStreak

users/{userId}/logs/{dateString}
  date, completions: { habitId: bool | number }
```

## 7. Verify

```bash
flutter pub get
flutter analyze
flutter run
```

Replace placeholder `google-services.json` / `firebase_options.dart` before shipping to production.
