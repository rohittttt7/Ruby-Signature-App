# Ruby’s Signature Android app

Version `0.3.0+8` implements the Version 0.3 native app brief. Build code 8 follows the earlier development build code 7, preserving the Android upgrade path. Browse the offline [Ruby’s Signature](https://rubyssignature.com/) catalog, view projects and prepare customer requests.

## Technology and requirements

- Flutter 3.50.1 stable and bundled Dart 3.14.0
- Material 3, `url_launcher` 6.3.3 for contact and maps, and `shared_preferences` for bookmarks
- Android SDK Platform 36, Build Tools 36.0.0, Android SDK Platform Tools and Command-line Tools
- Android Studio with its bundled Java runtime, plus Git and VS Code with the Flutter and Dart extensions
- An Android 7.0 (API 24) or newer phone or emulator. Catalog browsing works offline.

Review the [Flutter Android setup guide](https://docs.flutter.dev/platform-integration/android/setup) when configuring a new computer.

## Development and APK build

1. Open this repository in VS Code. Restart VS Code if the Flutter or Android SDK paths changed.
2. Open an integrated terminal and run `flutter pub get`.
3. Connect an Android phone with USB debugging enabled, or run `flutter emulators --launch Ruby_Signature_API_36` on the configured development computer.
4. Run `flutter devices` to see the device. Select it in the VS Code status bar and press **F5**. The terminal equivalent is `flutter run -d DEVICE_ID`, using the ID shown by `flutter devices`.

```powershell
flutter analyze
flutter test
flutter build apk --debug
```

The debug APK is generated at `build/app/outputs/flutter-apk/app-debug.apk`. The confirmed Android application ID is `com.rubyssignature.app`.

Release builds use a private Android signing key. The local `android/key.properties` file identifies the keystore and alias. For the Ruby’s Signature PKCS12 key, supply the password for the build through `RUBYS_SIGNATURE_KEYSTORE_PASSWORD`. Store the release keystore and its backup outside the repository. [Flutter Android signing guide](https://docs.flutter.dev/deployment/android#sign-the-app)

## Project structure

```text
android/                 Android manifest, resources and Gradle configuration
lib/main.dart            Flutter entry point
lib/app/                 App shell and light Material 3 theme
lib/core/                Company settings and contact launching
lib/features/splash/     Branded startup and initial loading UI
lib/features/catalog/    Catalog models, asset repository, native screens and galleries
assets/ruby/             Company logos, catalog snapshot and website photography
lib/features/customer/   Appointment, enquiry, validation and request review
lib/features/design_preferences/  Design interests and optional notes
lib/features/saved_designs/        Local website bookmarks
test/                    Native browsing, saved designs and customer form tests
CHANGELOG.md             Version history and validation
SETUP_REPORT.md          Environment, build and device test results
```

## Implemented features

- Original Ruby’s Signature wordmark and splash logo. The Android icon uses the monogram from the original logo.
- Native Home, Products, Designs, Book and More navigation, with Saved accessible from More and the browse screens
- Nine product collections, 20 interior projects, native detail screens, and showroom hours and directions
- Offline product search and project search by name and location. Room and style filters cover projects with supporting source material.
- Native appointment and enquiry forms with validation, design preferences, and a review step
- Appointment drafts addressed to the showroom’s WhatsApp or support email. Enquiry drafts use support email, with copy and native showroom contact options.
- Save and reopen product collections and design inspirations using local bookmarks
- Start an enquiry with the selected product category or request a similar design with a project reference attached
- About, showroom contact information, privacy information, and an optional link to open the official website in the browser

## Limitations and future development

The catalog is a bundled snapshot of the company’s public site. Website edits require refreshing `assets/ruby/catalog.json` and its photos for the next app build. The native forms prepare a draft that the customer reviews and sends. The showroom team confirms availability after receiving an appointment request. [Products](https://rubyssignature.com/pro/) · [Projects](https://rubyssignature.com/projects/) · [Showroom details](https://rubyssignature.com/contact/)

Saved designs are stored on the device. Native form details and design preferences stay in memory inside the app. Opening a draft or copying details passes them to the selected app or the clipboard. A future authorised backend would be needed for appointment acknowledgements, account sign-in, and synchronised request history.

See [reference app analysis](REFERENCE_APP_ANALYSIS.md), [brand assets](BRAND_ASSETS.md), and the [implementation report](IMPLEMENTATION_REPORT.md).
