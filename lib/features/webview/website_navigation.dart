import '../../core/app_constants.dart';

enum WebsiteDestination { internal, external, blocked }

WebsiteDestination classifyWebsiteUrl(Uri? uri) {
  if (uri == null || uri.authority.contains('@')) {
    return WebsiteDestination.blocked;
  }

  switch (uri.scheme) {
    case 'https' when uri.host.isNotEmpty && uri.port == 443:
      return uri.host == websiteHome.host ||
              uri.host == 'www.${websiteHome.host}'
          ? WebsiteDestination.internal
          : WebsiteDestination.external;
    case 'tel'
        when !uri.hasAuthority &&
            !uri.hasQuery &&
            !uri.hasFragment &&
            RegExp(r'^[+0-9(). -]+$').hasMatch(uri.path) &&
            RegExp(r'[0-9]').hasMatch(uri.path):
    case 'mailto' when !uri.hasAuthority && uri.path.isNotEmpty:
    case 'whatsapp'
        when uri.host == 'send' &&
            !uri.hasPort &&
            (uri.path.isEmpty || uri.path == '/'):
      return WebsiteDestination.external;
    default:
      return WebsiteDestination.blocked;
  }
}

Uri? whatsappWebFallback(Uri uri) {
  if (uri.scheme != 'whatsapp' ||
      classifyWebsiteUrl(uri) != WebsiteDestination.external) {
    return null;
  }
  final phone = uri.queryParameters['phone']?.replaceFirst('+', '');
  if (phone == null || !RegExp(r'^[1-9][0-9]{5,14}$').hasMatch(phone)) {
    return null;
  }
  final text = uri.queryParameters['text'];
  return Uri.https('wa.me', '/$phone', text == null ? null : {'text': text});
}
