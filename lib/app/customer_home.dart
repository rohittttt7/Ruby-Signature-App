import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/contact_launcher.dart';
import '../core/customer_config.dart';
import '../features/catalog/catalog.dart';
import '../features/catalog/catalog_pages.dart';
import '../features/customer/customer_request_form.dart';
import '../features/design_preferences/design_preferences_screen.dart';
import '../features/saved_designs/bookmark_store.dart';
import '../features/splash/splash_screen.dart';

enum CustomerTab { home, products, designs, appointments, more, saved }

class CustomerHome extends StatefulWidget {
  const CustomerHome({this.bookmarkStore, this.catalog, super.key});
  final BookmarkStore? bookmarkStore;
  final Catalog? catalog;

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  late final _store = widget.bookmarkStore ?? BookmarkStore();
  final _repository = CatalogRepository(rootBundle);
  late Future<Catalog> _catalog = widget.catalog == null
      ? _repository.load()
      : Future.value(widget.catalog);
  CustomerTab _tab = CustomerTab.home;
  String? _designReference;
  List<DesignBookmark> _bookmarks = [];
  Map<String, String> _preferences = {};
  bool _saving = false;
  bool _reading = false;
  bool _readFailed = false;

  void _select(CustomerTab tab) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _tab = tab);
    if (tab == CustomerTab.saved && !_saving) unawaited(_readBookmarks());
  }

  void _browse(CatalogType type) {
    _select(
      type == CatalogType.product ? CustomerTab.products : CustomerTab.designs,
    );
  }

  void _book({String? designReference}) {
    setState(() => _designReference = designReference);
    _select(CustomerTab.appointments);
  }

  void _notice(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _readBookmarks() async {
    if (_reading) return;
    setState(() {
      _reading = true;
      _readFailed = false;
    });
    try {
      final items = await _store.read();
      if (mounted) setState(() => _bookmarks = items);
    } on PlatformException {
      if (mounted) setState(() => _readFailed = true);
    } finally {
      if (mounted) setState(() => _reading = false);
    }
  }

  Future<void> _changeBookmark(
    DesignBookmark bookmark, {
    bool remove = false,
  }) async {
    if (_saving || _reading) return;
    setState(() => _saving = true);
    try {
      final items = await (remove
          ? _store.remove(bookmark.url)
          : _store.add(bookmark));
      if (mounted) setState(() => _bookmarks = items);
      if (!remove) _notice('Design saved.');
    } on PlatformException {
      _notice('Couldn’t update your saved designs. Try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _openDesign(CatalogEntry entry) {
    final bookmark = DesignBookmark.fromPage(entry.reference, entry.title);
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (detailContext) => CatalogDetail(
          entry: entry,
          enquire: entry.type == CatalogType.product
              ? () => _enquiry(category: entry.title)
              : null,
          save: () {
            if (bookmark != null) unawaited(_changeBookmark(bookmark));
          },
          appointment: () {
            Navigator.pop(detailContext);
            _book(designReference: entry.title);
          },
        ),
      ),
    );
  }

  void _openSaved(Catalog catalog, DesignBookmark bookmark) {
    final entry = catalog.entryFor(bookmark.url);
    if (entry != null) {
      _openDesign(entry);
      return;
    }
    final project = bookmark.url.pathSegments.first == 'projects';
    _browse(project ? CatalogType.project : CatalogType.product);
    if (bookmark.url.pathSegments.where((part) => part.isNotEmpty).length > 1) {
      _notice('This design isn’t in the current catalog.');
    }
  }

  Future<Map<String, String>?> _editPreferences() async {
    final result = await Navigator.push<Map<String, String>>(
      context,
      MaterialPageRoute(
        builder: (_) => DesignPreferencesScreen(initial: _preferences),
      ),
    );
    if (mounted && result != null) setState(() => _preferences = result);
    return result;
  }

  void _enquiry({String? category}) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Contact')),
          body: CustomerRequestForm(
            appointment: false,
            initialCategory: category,
            preferences: _preferences,
            editPreferences: _editPreferences,
            openContactPage: () => _contact(showEnquiry: false),
          ),
        ),
      ),
    );
  }

  Future<void> _external(Uri uri, String failure) async {
    if (!await openContactLink(uri)) _notice(failure);
  }

  void _contact({bool showEnquiry = true}) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Showrooms & contact')),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (showEnquiry)
                  FilledButton(
                    onPressed: _enquiry,
                    child: const Text('Send an enquiry'),
                  ),
                ListTile(
                  leading: const Icon(Icons.phone_outlined),
                  title: const Text('Call the showroom'),
                  subtitle: const Text(CustomerConfig.telephone),
                  onTap: () => _external(
                    Uri(scheme: 'tel', path: CustomerConfig.telephone),
                    'Couldn’t open a dialler.',
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.mail_outline),
                  title: const Text('Email support'),
                  subtitle: const Text(CustomerConfig.email),
                  onTap: () => _external(
                    Uri(scheme: 'mailto', path: CustomerConfig.email),
                    'Couldn’t open an email app.',
                  ),
                ),
                for (final showroom in CustomerConfig.showrooms)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.place_outlined),
                      title: Text(showroom.name),
                      subtitle: Text('${showroom.address}\n${showroom.hours}'),
                      trailing: const Icon(Icons.open_in_new),
                      onTap: () => _external(
                        Uri.parse(showroom.map),
                        'Couldn’t open directions.',
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _info(String title, String message) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _about(Catalog catalog) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (context) {
          final typography = Theme.of(context).textTheme;
          return Scaffold(
            appBar: AppBar(title: const Text('About Ruby’s Signature')),
            body: SafeArea(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 680),
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (catalog.portrait case final portrait?) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: AspectRatio(
                            aspectRatio: 1.15,
                            child: CatalogPhoto(portrait),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                      Text(
                        'Ruby Gupta',
                        style: typography.headlineMedium?.copyWith(
                          fontFamily: 'serif',
                        ),
                      ),
                      Text(
                        'Founder and chief designer',
                        style: typography.titleMedium,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Ruby Gupta founded Ruby’s Signature in 1999. The studio specialises in soft furnishings and has created collections and styled interiors for residential projects and show homes.',
                      ),
                      const SizedBox(height: 24),
                      Text('What we do', style: typography.titleLarge),
                      const SizedBox(height: 8),
                      const Text(
                        'Explore made-to-measure curtains, customised blinds, bedding, cushions and table linen. The studio also brings together wall coverings, trims and decorative objects to complement a room.',
                      ),
                      const SizedBox(height: 24),
                      Text('Visit a showroom', style: typography.titleLarge),
                      const SizedBox(height: 8),
                      Text(
                        CustomerConfig.showrooms
                            .map((room) => room.name)
                            .join(' and '),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        onPressed: _contact,
                        icon: const Icon(Icons.storefront_outlined),
                        label: const Text('Showroom hours & directions'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _more(Catalog catalog) => SafeArea(
    child: ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      children: [
        ListTile(
          leading: const Icon(Icons.bookmark_border),
          title: const Text('Saved designs'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _select(CustomerTab.saved),
        ),
        ListTile(
          leading: const Icon(Icons.event_outlined),
          title: const Text('Request an appointment'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _book,
        ),
        ListTile(
          leading: const Icon(Icons.design_services_outlined),
          title: const Text('Design preferences'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _editPreferences,
        ),
        ListTile(
          leading: const Icon(Icons.mail_outline),
          title: const Text('Contact Ruby’s Signature'),
          subtitle: const Text('Send a customer enquiry'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _enquiry,
        ),
        ListTile(
          leading: const Icon(Icons.storefront_outlined),
          title: const Text('Showrooms & contact'),
          subtitle: const Text('Hours, directions and phone'),
          trailing: const Icon(Icons.chevron_right),
          onTap: _contact,
        ),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About Ruby’s Signature'),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _about(catalog),
        ),
        ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: const Text('Privacy information'),
          onTap: () => _info(
            'Privacy information',
            'Saved designs stay on this device. Form details and design preferences are held in memory. Opening a message or copying details passes them to the selected app or clipboard.',
          ),
        ),
        ListTile(
          leading: const Icon(Icons.open_in_new),
          title: const Text('Open official website'),
          onTap: () => _external(websiteHome, 'Couldn’t open the website.'),
        ),
      ],
    ),
  );

  Widget _saved(Catalog catalog) {
    if (_reading) return const Center(child: CircularProgressIndicator());
    if (_readFailed) {
      return Center(
        child: TextButton(
          onPressed: _readBookmarks,
          child: const Text('Couldn’t load saved designs. Retry'),
        ),
      );
    }
    if (_bookmarks.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.bookmark_border, size: 36),
              const SizedBox(height: 12),
              Text(
                'No saved designs yet',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Open a product or project in Explore and tap Save design.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.tonal(
                onPressed: () => _browse(CatalogType.product),
                child: const Text('Explore designs'),
              ),
            ],
          ),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      children: [
        for (final bookmark in _bookmarks)
          Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: SizedBox.square(
                  dimension: 48,
                  child: CatalogPhoto(
                    catalog.entryFor(bookmark.url)?.images.firstOrNull,
                  ),
                ),
              ),
              title: Text(bookmark.title),
              onTap: () => _openSaved(catalog, bookmark),
              trailing: IconButton(
                tooltip: 'Remove saved design',
                onPressed: _saving
                    ? null
                    : () => _changeBookmark(bookmark, remove: true),
                icon: const Icon(Icons.bookmark_remove_outlined),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Catalog>(
    future: _catalog,
    builder: (context, snapshot) => ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: _buildDestination(context, snapshot),
      ),
    ),
  );

  Widget _buildDestination(
    BuildContext context,
    AsyncSnapshot<Catalog> snapshot,
  ) {
    if (snapshot.hasError) {
      return Scaffold(
        key: const ValueKey('catalog-error'),
        body: Center(
          child: FilledButton(
            onPressed: () => setState(() => _catalog = _repository.load()),
            child: const Text('Retry loading the catalog'),
          ),
        ),
      );
    }
    final catalog = snapshot.data;
    if (catalog == null) {
      return const Scaffold(
        key: ValueKey('catalog-loading'),
        body: SplashScreen(),
      );
    }
    return PopScope(
      canPop: _tab == CustomerTab.home,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _tab != CustomerTab.home) {
          _select(
            _tab == CustomerTab.saved ? CustomerTab.more : CustomerTab.home,
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: _tab == CustomerTab.saved
              ? BackButton(onPressed: () => _select(CustomerTab.more))
              : null,
          actions: [
            if (_tab == CustomerTab.home ||
                _tab == CustomerTab.products ||
                _tab == CustomerTab.designs)
              IconButton(
                tooltip: 'Open saved designs',
                onPressed: () => _select(CustomerTab.saved),
                icon: const Icon(Icons.bookmark_border),
              ),
          ],
          title: _tab == CustomerTab.home
              ? Image.asset(
                  brandWordmark,
                  width: 152,
                  height: 42,
                  fit: BoxFit.contain,
                  semanticLabel: appName,
                )
              : Text(switch (_tab) {
                  CustomerTab.products => 'Products',
                  CustomerTab.designs => 'Designs',
                  CustomerTab.appointments => 'Appointments',
                  CustomerTab.saved => 'Saved designs',
                  CustomerTab.more => 'More',
                  CustomerTab.home => appName,
                }),
        ),
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1000),
            child: IndexedStack(
              index: _tab.index,
              children: [
                NativeHome(
                  catalog: catalog,
                  browse: _browse,
                  open: _openDesign,
                  appointment: _book,
                  about: () => _about(catalog),
                  contact: _contact,
                ),
                NativeExplore(
                  catalog: catalog,
                  type: CatalogType.product,
                  open: _openDesign,
                ),
                NativeExplore(
                  catalog: catalog,
                  type: CatalogType.project,
                  open: _openDesign,
                ),
                CustomerRequestForm(
                  appointment: true,
                  preferences: _preferences,
                  editPreferences: _editPreferences,
                  openContactPage: _contact,
                  designReference: _designReference,
                  clearDesignReference: () =>
                      setState(() => _designReference = null),
                ),
                _more(catalog),
                _saved(catalog),
              ],
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab == CustomerTab.saved
              ? CustomerTab.more.index
              : _tab.index,
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) => _select(CustomerTab.values[index]),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.chair_outlined),
              label: 'Products',
            ),
            NavigationDestination(
              icon: Icon(Icons.photo_library_outlined),
              label: 'Designs',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_outlined),
              label: 'Book',
            ),
            NavigationDestination(icon: Icon(Icons.more_horiz), label: 'More'),
          ],
        ),
      ),
    );
  }
}
