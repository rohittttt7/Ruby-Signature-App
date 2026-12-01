import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../webview/website_navigation.dart';

class DesignBookmark {
  const DesignBookmark._(this.title, this.url);

  final String title;
  final Uri url;

  static DesignBookmark? fromPage(Uri url, String title) {
    const sections = {
      'pro',
      'product',
      'products',
      'product-category',
      'projects',
      'project',
    };
    if (classifyWebsiteUrl(url) != WebsiteDestination.internal ||
        url.pathSegments.isEmpty ||
        !sections.contains(url.pathSegments.first)) {
      return null;
    }
    final clean = Uri(
      scheme: 'https',
      host: url.host,
      pathSegments: url.pathSegments,
    );
    final name = title.trim();
    return DesignBookmark._(name.isEmpty ? clean.path : name, clean);
  }

  String encode() => jsonEncode({'title': title, 'url': url.toString()});

  static DesignBookmark? decode(String value) {
    try {
      final data = jsonDecode(value);
      if (data is! Map<String, dynamic>) return null;
      final title = data['title'];
      final raw = data['url'];
      if (title is! String || raw is! String) return null;
      final uri = Uri.tryParse(raw);
      return uri == null ? null : fromPage(uri, title);
    } on FormatException {
      return null;
    }
  }
}

class BookmarkStore {
  BookmarkStore({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;
  static const _key = 'saved_design_pages';

  Future<List<DesignBookmark>> read() async =>
      (await _preferences.getStringList(_key) ?? [])
          .map(DesignBookmark.decode)
          .whereType<DesignBookmark>()
          .toList();

  Future<List<DesignBookmark>> add(DesignBookmark bookmark) async {
    final bookmarks = await read();
    if (bookmarks.any((item) => item.url == bookmark.url)) return bookmarks;
    return _write([...bookmarks, bookmark]);
  }

  Future<List<DesignBookmark>> remove(Uri url) async =>
      _write((await read()).where((item) => item.url != url).toList());

  Future<List<DesignBookmark>> _write(List<DesignBookmark> bookmarks) async {
    await _preferences.setStringList(
      _key,
      bookmarks.map((item) => item.encode()).toList(),
    );
    return bookmarks;
  }
}
