import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import 'customer_config.dart';

Future<bool> openAppointmentWhatsApp(
  String summary, {
  Future<bool> Function(Uri)? launcher,
}) async {
  final app = Uri(
    scheme: 'whatsapp',
    host: 'send',
    query:
        'phone=${CustomerConfig.whatsAppNumber}'
        '&text=${Uri.encodeComponent(summary)}',
  );
  if (await openContactLink(app, launcher: launcher)) return true;
  return openContactLink(
    Uri.https('wa.me', '/${CustomerConfig.whatsAppNumber}', {'text': summary}),
    launcher: launcher,
  );
}

Future<bool> openContactLink(
  Uri uri, {
  Future<bool> Function(Uri)? launcher,
}) async {
  try {
    return await (launcher?.call(uri) ??
        launchUrl(uri, mode: LaunchMode.externalApplication));
  } on PlatformException {
    return false;
  }
}
