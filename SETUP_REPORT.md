# Ruby’s Signature Android setup and validation

## Native portfolio brief validation — 3 December 2026

Used the installed Flutter and Android toolchain. The delivered debug package is `com.rubyssignature.app`, version name `0.3.0`, version code `8`, minimum Android API 24 and target API 36. The earlier local build used version code 7. Android Build Tools verified the package, launch activity and packaged catalog and branding.

| Command | Result |
| --- | --- |
| `flutter pub get` | Passed. The resolver reported three newer transitive versions outside the current constraints. |
| `dart format .` | Passed. |
| `flutter analyze` | Passed with zero issues after correcting an initial null-aware collection lint. |
| `flutter test` | All 15 tests passed, including product search, populated product enquiries, design filters, project-linked requests, saving and removing references, app navigation and form validation. |
| `flutter build apk --debug` | Passed. Output is `build/app/outputs/flutter-apk/app-debug.apk`. |

Flutter widget tests exercised 360- and 414-pixel logical phone widths. All 84 referenced catalog photos were present.

The APK installed on an isolated Android 16 (API 36) Pixel 6 emulator. The smoke test opened Home and Designs, applied the Classic filter, opened Singh Residence, carried the project reference into Book, and used Android Back to return to Home. A separate cold launch displayed Home in airplane mode with no active default network. The first emulator attempt rejected the requested partition size. A supported partition size allowed the emulator to boot. Initial automation queried the accessibility hierarchy before the first frame, then succeeded once the app had drawn.

The earlier environment and build notes below are historical.

## Environment checked

| Component | Finding |
| --- | --- |
| Windows | Windows 11 Home Single Language 26H2, build `26300.9974`, x64 |
| Project | Reused the existing Android Flutter project in this repository. Dart package `rubys_signature_app`, version `0.1.0+1`, provisional Android ID `com.rubyssignature.ruby_signature`. |
| Flutter and Dart | Existing Flutter 3.50.1 stable and Dart 3.14.0 at `C:\Users\rohit\develop\flutter` |
| Android Studio and Java | Existing Android Studio Rabbit 2 Patch 3. Flutter used its bundled JetBrains Runtime 25.0.4.1. |
| Android SDK | Platform 36, Build Tools 36.0.0, Platform Tools 37.0.3, Command-line Tools 22.0 and NDK 28.2.13676358 |
| Emulator | Existing `Ruby_Signature_API_36` Pixel 6 virtual device with Android 16 (API 36), x64. The initial device check found no connected Android hardware. |
| Editor and version control | Existing VS Code 1.147.0, Flutter and Dart extensions 3.148.0, and Git 2.51.0.windows.1 |

The installed toolchain was reused. Pub resolved `webview_flutter` 4.14.1 and `url_launcher` 6.3.3 for this release. The existing app theme dependency `material_ui` resolved to 1.12.0. Exact direct and transitive versions are recorded in `pubspec.lock`.

## Commands executed

```text
flutter doctor -v
flutter --version
dart --version
git --version
flutter devices
flutter emulators
code --list-extensions --show-versions
flutter pub add webview_flutter url_launcher
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter build apk --debug
```

The Android plugin builds initially failed when closing Kotlin’s incremental caches. The project on `R:` and plugin sources cached on `C:` use different filesystem roots. `android/gradle.properties` uses `kotlin.incremental=false` so ordinary VS Code and Flutter builds use the same fix. [Kotlin incremental compilation settings](https://kotlinlang.org/docs/gradle-compilation-and-caches.html)

Flutter Doctor reports additional Android SDK agreements for packages outside this build and a Windows desktop C++ workload warning. The existing Android SDK licence covers the packages used for this build.

## Build and device validation

| Check | Result |
| --- | --- |
| Dependency resolution and static analysis | Passed. Flutter reported no analysis issues. |
| Automated tests | Five passed, covering startup branding and progress, trusted hosts, supported external links, blocked URLs, and the WhatsApp HTTPS fallback. |
| Android APK | Built and installed on the Pixel 6 emulator. Android package metadata reports version `0.1.0`, build `1`, min SDK 24 and target SDK 36. |
| Homepage and loading | The live homepage rendered with its images and mobile navigation. The loading indicator cleared and Android exposed the WebView content. |
| Internal navigation | Opened the live Products (`/pro/`), Projects (`/projects/`) and Contact (`/contact/`) pages through existing website links. |
| Android back | The system back key returned to the homepage from Products, Projects, Contact and the retried project page. At the homepage it followed normal Android back behaviour. |
| Telephone and email | The site's telephone link opened Android's dialler. Its email link opened Gmail. The Contact page was still active when returning. |
| External HTTPS | Android handed an HTTPS test link to Chrome. The emulator's Chrome first-run screen opened and Android Back returned to the app. |
| Contact form | The live form rendered, accepted local input and exposed its submit control. Delivery through the live form was outside the device check. |
| Internet interruption and Retry | Disabled Wi-Fi and mobile data on the test emulator. Opening a project showed the native error screen. Restored connectivity and tapped Retry. The same project rendered successfully. |
| Device coverage | The emulator was used for the device checks. Physical-device behaviour and the native WhatsApp app handoff remain unverified. |

The first cold debug launch exceeded Android’s activity wait timeout on the emulator. The activity then rendered the live homepage and remained available for the device checks.
The app logged no fatal Android runtime exception during that test session.

The verified debug APK is at `build/app/outputs/flutter-apk/app-debug.apk`.
