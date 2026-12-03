import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rubys_signature_app/features/catalog/catalog.dart';
import 'package:rubys_signature_app/features/splash/splash_screen.dart';

void main() {
  testWidgets(
    'splash displays the same wordmark as the Android launch screen',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: SplashScreen())),
      );

      final logo = tester.widget<Image>(find.byType(Image));
      expect((logo.image as AssetImage).assetName, brandWordmark);
      expect(tester.getSize(find.byType(Image)).width, 174);
    },
  );
}
