# Changelog

## 0.3.0+8 — Native app brief

- Added dedicated Products and Designs tabs, featured collections, and showroom access from Home.
- Added room and style filters for designs with supporting website descriptions. Project details show published locations where available.
- Added a similar-design request that carries the project reference into the existing appointment form and review.
- Kept saved designs accessible from the browse screens and More. Added an official website action in More.
- Separated bundled catalog loading from the model and documented the references, artwork, and implementation.
- Used version name 0.3.0 as requested with Android build code 8.

## 0.5.1

- Expanded all nine product collections with descriptions, enquiry guidance and a preselected product category.
- Added a native About page for Ruby Gupta, the studio, and its showrooms. Replaced incomplete project summaries where the website provided enough information.

## 0.5.0

- Refined Home, catalog cards, saved designs, and navigation with a consistent cream and forest green palette.
- Added offline catalog search and kept the appointment action visible while browsing design details.

## 0.4.1

- Matched the Android launch screen and Flutter loading screen with the original wordmark on a cream background.
- Added a brief fade into Home that respects reduced-motion settings. Refined the Home photo, app bar, and appointment action.

## 0.4.0

- Replaced Home and Explore’s WebView with native Flutter catalog and project screens. The bundled snapshot includes nine product collections, 20 projects, and 84 photos.
- Added native showroom, direction, and contact screens. Existing appointment and enquiry drafts, design preferences, and local bookmarks remain available.
- Used the original website wordmark and logo. The website returned the default WordPress favicon, so the Android launcher uses the company’s logo monogram.
- Compared Android entry points and bundled resources in the previous Ruby’s Signature APK and the official open-source NewPipe APK. Reviewed Flutter’s navigation samples for the tab and detail structure. [NewPipe release](https://github.com/TeamNewPipe/NewPipe/releases/tag/v0.29.3) · [Flutter samples](https://github.com/flutter/samples)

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
