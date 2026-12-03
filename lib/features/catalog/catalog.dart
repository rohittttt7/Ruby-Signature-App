import 'dart:convert';

import 'package:flutter/services.dart';

import '../../core/app_constants.dart';

const catalogAssetDirectory = 'assets/ruby/';
const brandWordmark = '${catalogAssetDirectory}wordmark.png';
const brandLogo = '${catalogAssetDirectory}logo.webp';

enum CatalogType { product, project }

class CatalogEntry {
  const CatalogEntry({
    required this.title,
    required this.type,
    required this.description,
    required this.path,
    required this.images,
    this.enquiryTip,
    this.location,
    this.rooms = const [],
    this.styles = const [],
  });

  final String title;
  final CatalogType type;
  final String description;
  final String path;
  final List<String> images;
  final String? enquiryTip;
  final String? location;
  final List<String> rooms;
  final List<String> styles;

  Uri get reference => websiteHome.resolve(path);
}

class Catalog {
  const Catalog({
    required this.hero,
    required this.portrait,
    required this.entries,
  });

  final String hero;
  final String? portrait;
  final List<CatalogEntry> entries;

  CatalogEntry? entryFor(Uri reference) {
    for (final entry in entries) {
      if (entry.reference.pathSegments.where((s) => s.isNotEmpty).join('/') ==
          reference.pathSegments.where((s) => s.isNotEmpty).join('/')) {
        return entry;
      }
    }
    return null;
  }
}

class CatalogRepository {
  const CatalogRepository(this.bundle);

  final AssetBundle bundle;

  Future<Catalog> load() async {
    final raw = await bundle.loadString('${catalogAssetDirectory}catalog.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return Catalog(
      hero: data['hero'] as String,
      portrait: data['portrait'] as String?,
      entries: [
        for (final entry in data['entries'] as List<dynamic>)
          CatalogEntry(
            title: entry['title'] as String,
            type: CatalogType.values.byName(entry['type'] as String),
            description: entry['description'] as String,
            path: entry['path'] as String,
            images: List<String>.unmodifiable(entry['images'] as List<dynamic>),
            enquiryTip: entry['enquiryTip'] as String?,
            location: entry['location'] as String?,
            rooms: List<String>.unmodifiable(
              entry['rooms'] as List? ?? const [],
            ),
            styles: List<String>.unmodifiable(
              entry['styles'] as List? ?? const [],
            ),
          ),
      ],
    );
  }
}
