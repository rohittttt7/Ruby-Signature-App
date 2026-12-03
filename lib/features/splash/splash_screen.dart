import 'package:material_ui/material_ui.dart';

import '../../core/app_constants.dart';
import '../catalog/catalog.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        label: 'Loading $appName',
        child: Image.asset(
          brandWordmark,
          width: 174,
          excludeFromSemantics: true,
          errorBuilder: (_, _, _) => const Text(appName),
        ),
      ),
    );
  }
}
