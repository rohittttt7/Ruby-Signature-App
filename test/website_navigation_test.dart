import 'package:flutter_test/flutter_test.dart';
import 'package:rubys_signature_app/features/webview/website_navigation.dart';

void main() {
  test('keeps only exact company HTTPS hosts inside the app', () {
    for (final link in [
      'https://rubyssignature.com/',
      'https://www.rubyssignature.com/projects?sort=new#gallery',
      'https://RUBYSSIGNATURE.COM:443/contact/',
    ]) {
      expect(classifyWebsiteUrl(Uri.parse(link)), WebsiteDestination.internal);
    }
    for (final link in [
      'https://rubyssignature.com.example.org/',
      'https://shop.rubyssignature.com/',
    ]) {
      expect(classifyWebsiteUrl(Uri.parse(link)), WebsiteDestination.external);
    }
  });

  test('hands supported external links to Android', () {
    for (final link in [
      'https://example.org/',
      'tel:+911234567890',
      'mailto:info@example.org?subject=Enquiry',
      'https://wa.me/911234567890',
      'whatsapp://send?phone=911234567890',
    ]) {
      expect(classifyWebsiteUrl(Uri.parse(link)), WebsiteDestination.external);
    }
  });

  test('rejects cleartext, unsafe schemes and ambiguous URLs', () {
    for (final link in [
      'http://rubyssignature.com/',
      'https://rubyssignature.com:8443/',
      'https://rubyssignature.com@example.org/',
      'https://user@rubyssignature.com/',
      'https:///rubyssignature.com',
      'file:///sdcard/example.html',
      'intent://example.org/',
      'javascript:alert(1)',
      'tel:*123%23',
      'whatsapp://unknown?phone=911234567890',
    ]) {
      expect(classifyWebsiteUrl(Uri.parse(link)), WebsiteDestination.blocked);
    }
    expect(classifyWebsiteUrl(null), WebsiteDestination.blocked);
  });

  test('builds the official WhatsApp web fallback for a valid number', () {
    final fallback = whatsappWebFallback(
      Uri.parse('whatsapp://send?phone=%2B911234567890&text=Hello%20there'),
    );
    expect(fallback?.host, 'wa.me');
    expect(fallback?.path, '/911234567890');
    expect(fallback?.queryParameters['text'], 'Hello there');
    expect(
      whatsappWebFallback(Uri.parse('whatsapp://send?phone=example.org')),
      isNull,
    );
  });
}
