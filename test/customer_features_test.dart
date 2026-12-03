import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rubys_signature_app/app/customer_home.dart';
import 'package:rubys_signature_app/core/contact_launcher.dart';
import 'package:rubys_signature_app/features/catalog/catalog.dart';
import 'package:rubys_signature_app/features/customer/customer_request_form.dart';
import 'package:rubys_signature_app/features/customer/request_data.dart';
import 'package:rubys_signature_app/features/saved_designs/bookmark_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryPreferences implements SharedPreferencesAsync {
  final _values = <String, List<String>>{};

  @override
  Future<List<String>?> getStringList(String key) async => _values[key];

  @override
  Future<void> setStringList(String key, List<String> value) async {
    _values[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('site-visit appointment reviews the date, time and preferences', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CustomerRequestForm(
            appointment: true,
            preferences: const {'Design interests': 'Curtains'},
            editPreferences: () async => null,
            openContactPage: () {},
          ),
        ),
      ),
    );

    Future<void> tap(Finder target) async {
      await tester.ensureVisible(target);
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> fill(String label, String value) async {
      final field = find.widgetWithText(TextFormField, label);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
    }

    await fill('Full name', 'Test Customer');
    await fill('Mobile number', '1234567890');
    await tap(find.text('Consultation type'));
    await tap(find.text('Site Visit / Measurement').last);
    await tap(find.text('Preferred date'));
    await tap(find.text('OK'));
    await tap(find.text('Preferred time'));
    await tap(find.text('OK'));
    await tap(find.text('Showroom or service location'));
    await tap(find.text('My location').last);
    final review = find.text('Review request');
    await tap(review);
    expect(find.text('This field is required.'), findsOneWidget);
    await fill('Site address', 'Sample test address');
    await tap(review);
    expect(find.text('Open email draft'), findsOneWidget);
    expect(find.text('Open WhatsApp'), findsOneWidget);
    expect(find.text('Open website contact form'), findsNothing);
    final summary = tester
        .widget<SelectableText>(find.byType(SelectableText))
        .data!;
    expect(summary, contains('Preferred date:'));
    expect(summary, contains('Preferred time:'));
    expect(summary, contains('Site address: Sample test address'));
    expect(summary, contains('Design interests: Curtains'));
  });

  test(
    'WhatsApp opens the showroom conversation with the prepared request',
    () async {
      const summary = 'Appointment request\nCurtains & blinds';
      final links = <Uri>[];
      final opened = await openAppointmentWhatsApp(
        summary,
        launcher: (uri) async {
          links.add(uri);
          return uri.scheme == 'https';
        },
      );
      expect(opened, isTrue);
      expect(links.first.scheme, 'whatsapp');
      expect(links.first.queryParameters, {
        'phone': '918307401849',
        'text': summary,
      });
      expect(links.last.host, 'wa.me');
      expect(links.last.path, '/918307401849');
      expect(links.last.queryParameters['text'], summary);
      expect(
        await openAppointmentWhatsApp(summary, launcher: (_) async => false),
        isFalse,
      );
    },
  );

  test('appointment date rejects past days and permits today', () {
    final today = DateTime(2026, 12, 1, 16);
    expect(appointmentDateError(DateTime(2026, 11, 30), today), isNotNull);
    expect(appointmentDateError(DateTime(2026, 12, 1), today), isNull);
    expect(appointmentDateError(DateTime(2026, 12, 2), today), isNull);
    expect(appointmentDateError(null, today), isNotNull);
  });

  test(
    'request details validate and summaries include only supplied values',
    () {
      expect(requiredField(' '), isNotNull);
      expect(mobileField('+91 83074 01849'), isNull);
      expect(mobileField('call me'), isNotNull);
      expect(emailField(''), isNull);
      expect(emailField('bad@'), isNotNull);
      expect(emailField('test@example.org'), isNull);
      expect(
        requestSummary('Appointment request', {
          'Full name': ' Customer ',
          'Email address': '',
          'Design interests': 'Curtains, Blinds',
        }),
        'Appointment request\n\nFull name: Customer\nDesign interests: Curtains, Blinds',
      );
    },
  );

  test(
    'saved bookmarks deduplicate, remove, and discard query and fragment data',
    () async {
      final storage = _MemoryPreferences();
      final store = BookmarkStore(preferences: storage);
      final bookmark = DesignBookmark.fromPage(
        Uri.parse('https://rubyssignature.com/projects/a/?token=private#frame'),
        ' Sample project ',
      )!;
      expect(bookmark.url.toString(), 'https://rubyssignature.com/projects/a/');
      expect(bookmark.title, 'Sample project');
      expect(await store.add(bookmark), hasLength(1));
      expect(await store.add(bookmark), hasLength(1));
      expect(
        (await BookmarkStore(preferences: storage).read()).single.title,
        bookmark.title,
      );
      expect(await store.remove(bookmark.url), isEmpty);
      expect(
        DesignBookmark.fromPage(
          Uri.parse('https://example.org/projects/a/'),
          'External',
        ),
        isNull,
      );
      expect(
        DesignBookmark.fromPage(
          Uri.parse('https://rubyssignature.com/contact/'),
          'Contact',
        ),
        isNull,
      );
    },
  );

  test('failed external launches return a failure without throwing', () async {
    final email = Uri.parse('mailto:example@example.org');
    expect(await openContactLink(email, launcher: (_) async => false), isFalse);
    expect(
      await openContactLink(
        email,
        launcher: (_) async => throw PlatformException(code: 'NO_APP'),
      ),
      isFalse,
    );
    expect(await openContactLink(email, launcher: (_) async => true), isTrue);
  });

  for (final appointment in [true, false]) {
    testWidgets(
      '${appointment ? 'appointment' : 'enquiry'} form blocks empty reviews',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CustomerRequestForm(
                appointment: appointment,
                preferences: const {},
                editPreferences: () async => null,
                openContactPage: () {},
              ),
            ),
          ),
        );
        final review = find.text('Review request');
        await tester.ensureVisible(review);
        await tester.tap(review);
        await tester.pumpAndSettle();
        expect(find.text('Enter a valid mobile number.'), findsOneWidget);
        expect(
          find.text(
            appointment
                ? 'Choose a preferred date.'
                : 'This field is required.',
          ),
          appointment ? findsOneWidget : findsWidgets,
        );
      },
    );
  }

  testWidgets(
    'native destinations browse, save and reopen designs and open customer forms',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(414, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final catalog = (await tester.runAsync(
        CatalogRepository(rootBundle).load,
      ))!;
      await tester.pumpWidget(
        MaterialApp(
          home: CustomerHome(
            catalog: catalog,
            bookmarkStore: BookmarkStore(preferences: _MemoryPreferences()),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Interior design & home furnishings'), findsOneWidget);
      await tester.tap(find.text('Products'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'no matches here');
      await tester.pumpAndSettle();
      expect(find.textContaining('No matches.'), findsOneWidget);
      await tester.tap(find.byTooltip('Clear search'));
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Curtains'));
      await tester.pumpAndSettle();
      expect(find.text('Product collection'), findsOneWidget);
      final enquire = find.text('Enquire about this collection');
      await tester.ensureVisible(enquire);
      await tester.tap(enquire);
      await tester.pumpAndSettle();
      expect(
        tester
            .state<FormFieldState<String>>(
              find.widgetWithText(
                DropdownButtonFormField<String>,
                'Product category',
              ),
            )
            .value,
        'Curtains',
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Save design'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Open saved designs'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Curtains'));
      await tester.pumpAndSettle();
      expect(find.text('Product collection'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Remove saved design'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Book'));
      await tester.pumpAndSettle();
      expect(find.text('Request an appointment'), findsOneWidget);
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saved designs'));
      await tester.pumpAndSettle();
      expect(find.text('No saved designs yet'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.more_horiz));
      await tester.pumpAndSettle();
      await tester.tap(find.text('About Ruby’s Signature'));
      await tester.pumpAndSettle();
      expect(find.text('Founder and chief designer'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Contact Ruby’s Signature'));
      await tester.pumpAndSettle();
      expect(find.text('Customer enquiry'), findsOneWidget);
    },
  );

  testWidgets('design filters link published projects to a request', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final catalog = (await tester.runAsync(
      CatalogRepository(rootBundle).load,
    ))!;
    await tester.pumpWidget(MaterialApp(home: CustomerHome(catalog: catalog)));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Designs'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilterChip, 'Classic'));
    await tester.pumpAndSettle();
    expect(find.text('Noble Callista, Delhi'), findsNothing);
    await tester.tap(find.text('Singh Residence, Chandigarh'));
    await tester.pumpAndSettle();
    expect(find.text('Chandigarh'), findsOneWidget);
    await tester.tap(find.text('Request a similar design'));
    await tester.pumpAndSettle();
    expect(find.text('Design reference'), findsOneWidget);
    expect(find.text('Singh Residence, Chandigarh'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byTooltip('Open saved designs'), findsOneWidget);
  });
}
