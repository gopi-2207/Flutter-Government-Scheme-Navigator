# Government System Navigator — Firebase-connected project

This archive is based on the uploaded Flutter project. Existing onboarding, login/register UI and most existing screens are retained. The Firebase data layer and core admin/citizen data flows have been updated.

## Firebase project detected
- Firebase project ID in `lib/firebase_options.dart`: `government-scheme-navigator`
- Cloud Firestore is configured in the Flutter app.
- The uploaded screenshot showed a `connection_test` collection. That test record alone does not prove all app collections are configured.

## Changes included
- Added `lib/services/firestore_repository.dart` as a shared Firestore repository.
- Registration stores a citizen profile in `users/{FirebaseAuth uid}` with role `citizen` and status `Active`.
- Citizen login verifies that a Firestore profile exists and is not disabled.
- Admin login now uses Firebase Authentication and checks `users/{uid}.role == "admin"`; the previous simulated timer login was removed.
- Admin Manage Users streams the real `users` collection. Newly registered citizens appear automatically. Admins can disable/enable Firestore profiles and remove a Firestore profile.
- Manage Services and Manage Schemes now stream Firestore and support create, edit, active/inactive status, and delete.
- Add/Edit Service and Add/Edit Scheme save changes to Firestore.
- Citizen Categories and Search screens read active services and schemes from Firestore in real time.
- Manage Categories, Manage Documents, Manage Applications and Admin Notifications now use Firestore-backed lists and allow adding/removing records.
- Added `firestore.rules` with citizen/admin access separation.

## Important setup steps (required)
1. Open the project folder in Android Studio or VS Code.
2. Run `flutter pub get`.
3. In Firebase Console, open Firestore Database → Rules.
4. Replace the rules with the contents of `firestore.rules`, then Publish.
5. In Firebase Console → Authentication → Sign-in method, enable Email/Password.
6. Create your first administrator account in Firebase Authentication → Users → Add user.
7. Copy that account's UID. In Firestore, create `users/{that exact UID}` with:
   - `uid` (string): same UID
   - `name` (string): Administrator
   - `email` (string): admin email
   - `phone` (string): contact number (or empty string)
   - `role` (string): `admin`
   - `status` (string): `Active`
8. Run `flutter run` and test with a normal citizen account and the admin account.

## Admin-created users and Firebase Authentication limitation
A Flutter client must not create other people's Firebase Authentication accounts using an administrator password or privileged credentials. This project lists registered Firebase Auth users through their Firestore profile documents. To create a login-capable account from the admin panel, use a trusted server (Firebase Admin SDK / Cloud Functions) and an invitation flow. Do not put a service-account JSON file or Admin SDK private key in the Flutter app. On the Firebase Spark plan, deployable Cloud Functions may require upgrading to Blaze; alternatively create the account in Firebase Console Authentication and let the person set/reset their password.

The Manage Users delete action deletes the Firestore profile only; it does not delete the Firebase Authentication identity. Disabling a profile is the safer reversible action. Existing signed-in sessions may need to reauthenticate for status changes to take effect.

## Firestore collections used
- `users` — one profile per Firebase Auth UID
- `services` — government services managed by admins
- `schemes` — welfare schemes managed by admins
- `categories` — service/scheme categories
- `documents` — document catalogue records
- `applications` — citizen application records (records must include `userId`)
- `notifications` — admin-created notifications
- `connection_test` — optional diagnostic collection

## Run and validate
```bash
flutter pub get
flutter analyze
flutter run
```
Test in this order:
1. Register a citizen and verify `users/{uid}` appears in Firestore.
2. Sign in as that citizen.
3. Sign in as admin and confirm the same citizen appears in Manage Users.
4. Add a service and verify it appears in both Manage Services and the citizen Services tab.
5. Add a scheme and verify it appears in both Manage Schemes and the citizen Schemes tab.
6. Edit, deactivate, reactivate and delete a test record.

## Notes
- Firestore data is live; existing hardcoded sample cards on unrelated legacy screens have not all been migrated.
- Analytics, some profile preferences, nearby offices and a few legacy detail/utility screens still need their own data model and UI wiring before they can be considered fully dynamic.
- No build can be certified as error-free without running `flutter analyze` and testing on the target device with your Firebase project's live security rules. This environment did not have the Flutter/Dart SDK installed, so those commands were not run here.
