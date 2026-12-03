# Ruby’s Signature native Android implementation

The workspace started at development build `0.5.1+7`. It already contained native Home and Explore screens, structured product and project content, a branded splash, appointment and enquiry forms, local saved items, and showroom information. The WebView screen was absent. The remaining website navigation utility supported bookmark URLs and safe external links.

Git checkpoint `06039b1` at `refs/checkpoints/ruby-native-brief` captures the tracked and untracked, non-ignored source before these changes. The working branch and staging area were preserved. The deliverable uses the brief’s version name `0.3.0` and a higher Android version code, `8`, so existing debug installations can update.

## Changes

| Files | Changes |
| --- | --- |
| `lib/app/customer_home.dart` | Home, Products, Designs, Book and More navigation. Saved designs are available from More and a bookmark shortcut. The shell opens native detail screens, carries project references to Book and opens the official website externally on request. |
| `lib/features/catalog/catalog.dart` and `catalog_pages.dart` | Catalog repository backed by the Flutter asset bundle, featured collections, separate search views, design filters, published locations and the similar-design action. |
| `assets/ruby/catalog.json` | Offline data for nine product collections and 20 projects. Room and style filters are editorial labels grounded in project content, and untagged projects appear in the unfiltered portfolio. |
| `lib/features/customer/customer_request_form.dart` | Displays the optional design reference with a clear action and includes it in the reviewed request. |
| `pubspec.yaml` and `test/customer_features_test.dart` | Requested version with monotonic build code and updated native workflow tests. |
| `README.md`, `CHANGELOG.md`, `SETUP_REPORT.md` | Updated usage, version history and validation. |
| `REFERENCE_APP_ANALYSIS.md`, `BRAND_ASSETS.md`, `IMPLEMENTATION_REPORT.md` | Research, asset provenance and handover. |

The app uses the official Ruby’s Signature wordmark and artwork, original product and project photographs, a bundled catalog and local bookmarks. The product and project photo sources are documented in the brand report. Browsing and request preparation work using bundled or in-memory data. WhatsApp, email, maps and the official website use the selected external application. Opening a draft indicates hand-off to that app. Appointment availability is confirmed by showroom staff.

## Research and validation

Reviewed the public Android listings and screenshots for IKEA, Pepperfry, Houzz and HomeLane. Reviewed Flutter’s architecture guide and Compass case study. [Reference analysis](REFERENCE_APP_ANALYSIS.md) · [Brand verification](BRAND_ASSETS.md)

Dependency resolution, formatting, analysis, all 15 tests and the debug APK build passed. The APK contains the expected native launcher activity, bundled catalog and original logo assets. See the [setup report](SETUP_REPORT.md) for the commands and smoke-test results.

Deliverable path in the workspace is `build/app/outputs/flutter-apk/app-debug.apk`.

## Remaining information and next improvements

- Request approved brand colour, font and launcher icon specifications from the brand owner.
- Request a collection and project update process or a documented content API. The current data comes from the bundled website snapshot. A complete room-by-photo index would support even more precise gallery filters.
- Verify the published consultation types and request instructions with showroom staff. Add real request acknowledgement, accounts or project status once an authorised service is available.
- Prepare a separately signed release when publication is authorised.
