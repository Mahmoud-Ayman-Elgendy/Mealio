# Meal Finder

Flutter app to search recipes (TheMealDB live API), browse by category, view
details, and save favorites per user in Cloud Firestore.

## Features
- Firebase Auth: sign up / sign in / sign out (with a Yes/No confirmation)
- Cloud Firestore: favorites at `users/{uid}/favorites/{mealId}` (real-time sync across devices)
- Live API (TheMealDB, `http`): search, categories, details, random meal
- Typed `fromJson` models; loading / empty / timeout / offline states with Retry
- Provider state management; responsive grid (LayoutBuilder)
- Animations: Hero image, AnimatedSwitcher (heart button + auth title)
- Dark mode (saved with SharedPreferencesAsync)
- Bonus: strict Firestore Security Rules (`firestore.rules`) + offline persistence
  (favorites are stored with full details, so they open offline; a
  "Syncing changes..." banner shows while changes wait for the server)

## Structure
```
lib/
  models/      meal.dart, category.dart
  services/    meal_service.dart, favorites_service.dart
  providers/   auth_provider.dart, meal_provider.dart, theme_provider.dart
  screens/     auth, home, meal_detail, favorites
  widgets/     meal_card.dart, state_views.dart, theme_toggle.dart
```

## Setup
1. `flutter pub add firebase_core firebase_auth cloud_firestore provider http shared_preferences`
2. `dart pub global activate flutterfire_cli` then `flutterfire configure`
   (generates `lib/firebase_options.dart`, which is git-ignored)
3. Firebase console: enable Email/Password auth, create Firestore, paste `firestore.rules`
4. Android: `<uses-permission android:name="android.permission.INTERNET"/>` in `AndroidManifest.xml`
5. `flutter run` | APK: `flutter build apk --release`
