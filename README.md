# Ruby’s Signature Android app

Version `0.3.0` combines the [Ruby’s Signature website](https://rubyssignature.com/) with native customer-service screens on Android.

## Technology and requirements

- Flutter 3.50.1 stable and bundled Dart 3.14.0
- Material 3, `webview_flutter` 4.14.1, `url_launcher` 6.3.3, and `shared_preferences` for bookmarks
- Android SDK Platform 36, Build Tools 36.0.0, Android SDK Platform Tools and Command-line Tools
- Android Studio with its bundled Java runtime, plus Git and VS Code with the Flutter and Dart extensions
- An Android 7.0 (API 24) or newer phone or emulator with Android System WebView and internet access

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
lib/features/webview/    Website screen, navigation rules and error recovery
lib/features/customer/   Appointment, enquiry, validation and request review
lib/features/design_preferences/  Design interests and optional notes
lib/features/saved_designs/        Local website bookmarks
test/                    Website and native customer feature tests
CHANGELOG.md             Version history and validation
SETUP_REPORT.md          Environment, build and device test results
```

## Implemented features

- Branded text splash and loading indicators for website navigation
- Website browsing with JavaScript, responsive content, and standard WebView cookies
- Android back navigation through the website’s history
- Native error screen and Retry for failed or stalled page loads
- Internal HTTPS navigation on the company’s root and `www` domains, with supported telephone, email, WhatsApp, and other HTTPS links handed to Android
- Home, Explore, Appointments, Saved and More navigation, using one website WebView
- Native appointment and enquiry forms with validation, design preferences, and a review step
- Appointment drafts addressed to the showroom’s WhatsApp or support email. Enquiry drafts use support email, with copy and website contact options.
- Save or remove product and project page references in Explore and reopen them from Saved

## Limitations and future development

The company name serves as the splash identity until an authorised logo asset is supplied. Page content and website forms are governed by the live website and Android WebView. The native forms prepare a draft that the customer reviews and sends. The showroom team confirms availability after receiving an appointment request.

Saved designs are stored on the device. Native form details and design preferences stay in memory inside the app. Opening a draft or copying details passes them to the selected app or the clipboard. A future authorised backend would be needed for appointment acknowledgements, account sign-in, and synchronised request history.
