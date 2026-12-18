# Recipes App

Flutter app to search real recipes and save your favorites.
Mobile Programming course project - Alexandria National University.

## Features
- Register / Login with Firebase Authentication (email + password)
- Search recipes from the live **TheMealDB** API (http)
- Loading, empty, timeout and offline states, with a Retry button
- Save / remove favorites in **Cloud Firestore** (live, real-time)
- Strict Firestore Security Rules (each user sees only his own data)
- Offline persistence (Firestore cache, on by default on mobile)
- State management with **Provider**

## Screens
Login -> Register -> Home (search) -> Favorites

## Project structure
```
lib/
  main.dart
  models/      meal.dart            (fromJson / toJson)
  services/    meal_service.dart    (API)   fav_service.dart (Firestore)
  providers/   meals_provider.dart  (Provider)
  screens/     login, register, home, favorites
  widgets/     auth_form.dart, meal_tile.dart
```

## Run it
```
flutter pub get
flutterfire configure      # creates lib/firebase_options.dart for YOUR Firebase project
flutter run
```
In the Firebase console: enable **Authentication > Email/Password** and create
**Firestore Database**, then paste `firestore.rules` in Firestore > Rules > Publish.

## Build the APK
```
flutter build apk --release
```
