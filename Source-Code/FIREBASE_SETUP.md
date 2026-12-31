# Firebase Setup Guide for Splitra

Splitra includes `firebase_core`, `firebase_auth`, and `cloud_firestore`, along with:
- `lib/firebase_options.dart` — platform configuration template
- `lib/core/config/firebase_bootstrap.dart` — safe initialization with local fallback
- `lib/data/repositories/firebase_auth_repository.dart` — Firebase Auth + offline fallback
- `lib/data/repositories/firestore_sync_service.dart` — Cloud Firestore sync for `users`, `groups`, `expenses`, `expense_requests`, and `payments`
- `firestore.rules` — strict security rules requiring authentication and owner/member scoping

## Connect Your Firebase Project

1. Install the FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```
2. Sign in to Firebase and generate real credentials (replaces `lib/firebase_options.dart`, `google-services.json`, and `GoogleService-Info.plist`):
   ```bash
   firebase login
   flutterfire configure
   ```
3. In the [Firebase Console](https://console.firebase.google.com/):
   - Enable **Authentication → Sign-in method → Email/Password**.
   - Create a **Cloud Firestore** database in production mode.
4. Deploy the included security rules:
   ```bash
   firebase deploy --only firestore:rules
   ```

Until real credentials are configured via `flutterfire configure`, Splitra automatically runs in **local fallback mode** so all features, tests, and builds continue working safely without crashing.
