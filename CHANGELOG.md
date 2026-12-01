# Changelog

## 0.3.0

- Appointment review offers WhatsApp at +91 83074 01849 and the existing support email. Customers review and send the prepared draft in the selected app.

### Added

- Home, Explore, Appointments, Saved and More tabs.
- Native appointment requests with consultation type, date, time, location, and a required address for site visits.
- Native customer enquiries and reusable design preferences.
- Review before email hand-off, with copy and website contact options.
- Local bookmarks for product and project pages, with duplicate prevention and removal.
- Customer contact, privacy information and company information from More.

### Website features

The existing WebView instance continues to serve the homepage, product, project and contact pages. It retains the splash, loading, Retry, external link handling and Android back handling.

### Changed files

- `lib/app/` adds the customer navigation shell and form theme.
- `lib/core/` adds configurable services, contact details and external launcher handling.
- `lib/features/customer/`, `design_preferences/` and `saved_designs/` add native customer features.
- `lib/features/webview/webview_screen.dart` exposes trusted page navigation and bookmark metadata.
- `pubspec.yaml` and `pubspec.lock` add `shared_preferences` and set version `0.3.0+3`.
- `test/customer_features_test.dart` covers forms, navigation, bookmarks and hand-off failures.

### Reliability and limitations

- Date selection prevents past appointments, and request review avoids implying that a draft has been sent or an appointment confirmed.
- Bookmark URLs omit query strings and fragments. Only bookmark details are stored using local preferences.
- Customer information and design preferences remain in memory inside the app. Opening a draft or copying details passes them to the receiving app or clipboard.
- A future authorised backend is required for direct submissions, availability confirmations, user accounts and cross-device request history.

### Validation

- Ran `flutter pub get`, `dart format .`, `flutter analyze`, `flutter test`, and `flutter build apk --debug`. Static analysis was clean and all 14 tests passed after adding WhatsApp.
- Automated checks verified the two appointment buttons, the prefilled WhatsApp message, and the browser fallback using a simulated launcher.
- Android API 36 emulator installed the 0.3.0 debug APK and displayed the live site. Products, Projects and Contact rendered, and system Back returned to Home from each.
- The site’s contact form accepted local input and displayed its submit control. Its phone link opened the Android dialler.
- Saved a live project page, reopened it, and removed it. The Saved section displayed its empty state again.
- Selected design preferences and reviewed an appointment with a date, time and location. Android opened an email draft for the reviewed request.
- Completed and reviewed a native customer enquiry with fictional details.
- With Wi-Fi and mobile data disabled, a live project link showed the native error screen. Retry loaded the same project after connectivity was restored.
- Device checks used the live website for browsing and the native email composer for draft hand-off. Live form submission and email delivery were outside the checks.
