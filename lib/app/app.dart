import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import 'customer_home.dart';
import 'theme.dart';

class RubySignatureApp extends StatelessWidget {
  const RubySignatureApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: appName,
      debugShowCheckedModeBanner: false,
      theme: signatureTheme,
      home: const CustomerHome(),
    );
  }
}
