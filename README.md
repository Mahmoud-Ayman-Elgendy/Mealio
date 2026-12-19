# Meal Finder

Meal Finder is a Flutter application for discovering recipes through TheMealDB. Users can search for meals, browse categories, open full recipe details, and save favorites to their Firebase account.

## Features

- **Account access:** Email and password sign-up, sign-in, and sign-out using Firebase Authentication.
- **Recipe discovery:** Search by meal name, browse TheMealDB categories, and open a random meal.
- **Recipe details:** View meal images, category, cuisine, ingredients, and cooking instructions.
- **Favorites:** Save and remove meals in Cloud Firestore. Favorites are scoped to the signed-in user's UID and update through a real-time stream.
- **Offline favorite access:** Firestore persistence is enabled, and full recipe details are stored with each favorite so saved meals can be opened offline.
- **Responsive interface:** A grid adapts to available width, with constrained detail content for larger displays.
- **App preferences:** Light and dark themes; the selected theme is saved locally.
- **Feedback and recovery:** Loading, empty, timeout, offline, and API error states include retry actions where supported.
- **Firestore protection:** `firestore.rules` restricts favorite access to the owning user and validates the meal document ID.

## Screens and navigation

1. **Authentication:** Sign in or create an account. Successful authentication opens the home screen.
2. **Home:** Search meals, select a category, open a random meal, view favorites, switch theme, or sign out.
3. **Meal details:** Open a recipe from search results or favorites; toggle its favorite status.
4. **Favorites:** Browse saved meals, open their details, or remove them with a swipe.

## Architecture

```text
lib/
  models/       Typed API and Firestore data models
  providers/    Authentication, meal discovery, and theme state
  screens/      Authentication, home, favorites, and meal details
  services/     TheMealDB requests and Firestore favorites
  widgets/      Meal cards, loading/error/empty states, and theme toggle
```

`Provider` exposes app state to the UI. `MealService` handles TheMealDB requests and maps JSON responses to `Meal` and `Category` models. `FavoritesService` reads and writes user-scoped Firestore documents. Firebase configuration is initialized from `lib/firebase_options.dart`.

## Requirements

- Flutter SDK and Dart SDK compatible with the constraints in `pubspec.yaml`.
- A Firebase project with **Email/Password** Authentication enabled and Cloud Firestore created.
- FlutterFire CLI for generating platform configuration.
- Internet access for TheMealDB and Firebase services.

Firebase Storage is not used: the app displays remote recipe images and does not upload user media or files.

## Setup

1. Install Flutter and verify the installation with `flutter doctor`.
2. From the project root, install the dependencies declared in `pubspec.yaml`:

   ```bash
   flutter pub get
   ```

3. Configure FlutterFire for the Firebase project and the target platforms:

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

   This generates `lib/firebase_options.dart`. Keep project configuration appropriate for your repository; never commit service-account credentials or private keys.

4. In Firebase Console, enable Email/Password under Authentication and create a Cloud Firestore database.
5. Publish the supplied rules to Firestore (Firebase Console or Firebase CLI):

   ```bash
   firebase deploy --only firestore:rules
   ```

6. Android debug and profile manifests already declare the `INTERNET` permission. Before distributing a release APK, verify the merged release manifest also contains it.
7. Run the app on a configured device or emulator:

   ```bash
   flutter run
   ```

## Build an Android APK

```bash
flutter build apk --release
```

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. Configure Firebase for Android and verify the Android internet permission before distributing the build.

## Testing status

The Pixel 7 emulator walkthrough covered authentication, live recipe discovery, details, favorites, theme switching, and sign-out confirmation. A clean offline dependency/build verification was blocked because the cached `flutter_launcher_icons` package and complete `.dart_tool` package graph were unavailable. No package was downloaded. The existing `test/widget_test.dart` is a scaffold profile/navigation example, not Meal Finder coverage.

## Project guidelines mapping

| Guideline | Project evidence |
|---|---|
| At least 3-4 connected screens | Authentication, home, meal details, and favorites |
| Firebase Authentication and Firestore | Email/password auth; user-scoped real-time favorites |
| Live external API and typed models | TheMealDB through `http`; `Meal.fromJson` and `Category.fromJson` |
| State management and responsive UI | Provider; width-based meal grid and constrained details |
| README and clean `.gitignore` | This guide; Flutter build and cache artifacts are ignored |
| Technical report and demo | See the accompanying report; demonstrate API, Firebase, and recovery paths |

## License and attribution

Recipe data and images are provided by [TheMealDB](https://www.themealdb.com/). Add the course team's chosen project license and contributor details before publishing the repository.

## Screenshots

Emulator evidence and the complete technical walkthrough are included in [Meal_Finder_Technical_Report.pdf](Meal_Finder_Technical_Report.pdf). Individual captured screens are in [screenshots/](screenshots/).
