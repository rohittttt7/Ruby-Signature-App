import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rubys_signature_app/core/app_constants.dart';
import 'package:rubys_signature_app/features/splash/splash_screen.dart';

void main() {
  testWidgets('splash displays the company name and loading indicator', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SplashScreen(progress: 0.4))),
    );

    expect(find.text(appName), findsOneWidget);
    expect(
      tester
          .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
          .value,
      0.4,
    );
  });
}
