import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/contact_launcher.dart';
import '../core/customer_config.dart';
import '../features/customer/customer_request_form.dart';
import '../features/design_preferences/design_preferences_screen.dart';
import '../features/saved_designs/bookmark_store.dart';
import '../features/webview/webview_screen.dart';

enum CustomerTab { home, explore, appointments, saved, more }

class CustomerHome extends StatefulWidget {
  const CustomerHome({this.website, this.bookmarkStore, super.key});

  final Widget? website;
  final BookmarkStore? bookmarkStore;

  @override
  State<CustomerHome> createState() => _CustomerHomeState();
}

class _CustomerHomeState extends State<CustomerHome> {
  final _website = GlobalKey<WebViewScreenState>();
  late final _store = widget.bookmarkStore ?? BookmarkStore();
  CustomerTab _tab = CustomerTab.home;
  List<DesignBookmark> _bookmarks = [];
  Map<String, String> _preferences = {};
  bool _saving = false;
  bool _reading = false;
  bool _readFailed = false;

  bool get _showingWebsite =>
      _tab == CustomerTab.home || _tab == CustomerTab.explore;

  void _select(CustomerTab tab) {
    setState(() => _tab = tab);
    if (tab == CustomerTab.saved && !_saving) unawaited(_readBookmarks());
    if (tab == CustomerTab.home) {
      unawaited(_website.currentState?.openPage(websiteHome));
    }
  }

  void _openWebsite(Uri page) {
    setState(() => _tab = CustomerTab.explore);
    unawaited(_website.currentState?.openPage(page));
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

  Future<void> _changeBookmarks({Uri? remove}) async {
    if (_saving || _reading) return;
    setState(() => _saving = true);
    try {
      if (remove != null) {
        final items = await _store.remove(remove);
        if (mounted) setState(() => _bookmarks = items);
      } else {
        final bookmark = await _website.currentState?.currentBookmark();
        if (!mounted) return;
        if (bookmark == null) {
          _notice('Open a product or project page first.');
          return;
        }
        final items = await _store.add(bookmark);
        if (mounted) setState(() => _bookmarks = items);
        _notice('Page saved.');
      }
    } on PlatformException {
      _notice('Couldn’t update your saved designs. Try again.');
    } finally {
      if (mounted) setState(() => _saving = false);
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

  void _enquiry() {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Contact')),
          body: CustomerRequestForm(
            appointment: false,
            preferences: _preferences,
            editPreferences: _editPreferences,
            openContactPage: () {
              Navigator.pop(context);
              _openWebsite(CustomerConfig.contact);
            },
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

  Widget _more() => SafeArea(
    child: ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        ListTile(
          leading: const Icon(Icons.bookmarks_outlined),
          title: const Text('My saved designs'),
          onTap: () => _select(CustomerTab.saved),
        ),
        ListTile(
          leading: const Icon(Icons.calendar_today_outlined),
          title: const Text('Request appointment'),
          onTap: () => _select(CustomerTab.appointments),
        ),
        ListTile(
          leading: const Icon(Icons.design_services_outlined),
          title: const Text('Design preferences'),
          onTap: _editPreferences,
        ),
        ListTile(
          leading: const Icon(Icons.mail_outline),
          title: const Text('Contact Ruby’s Signature'),
          onTap: _enquiry,
        ),
        ListTile(
          leading: const Icon(Icons.phone_outlined),
          title: const Text('Call the showroom'),
          onTap: () async {
            if (!await openContactLink(
              Uri(scheme: 'tel', path: CustomerConfig.telephone),
            )) {
              _notice('Couldn’t open a dialler.');
            }
          },
        ),
        ListTile(
          leading: const Icon(Icons.info_outline),
          title: const Text('About Ruby’s Signature'),
          onTap: () => _info(
            appName,
            'Interior design and home furnishings, with showrooms in Chandigarh and Yamunanagar.',
          ),
        ),
        ListTile(
          leading: const Icon(Icons.language),
          title: const Text('Open website'),
          onTap: () => _openWebsite(websiteHome),
        ),
        ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: const Text('Privacy information'),
          onTap: () => _info(
            'Privacy information',
            'Saved designs stay on this device. Form details and design preferences are held in memory while the app is open. If you open an email draft or copy your details, the receiving app or clipboard handles that information. The website uses its own cookies and forms.',
          ),
        ),
      ],
    ),
  );

  Widget _saved() {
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
              const Text('No saved designs yet'),
              const Text(
                'Open a product or project in Explore and tap Save page.',
                textAlign: TextAlign.center,
              ),
              TextButton(
                onPressed: () => _select(CustomerTab.explore),
                child: const Text('Explore designs'),
              ),
            ],
          ),
        ),
      );
    }
    return ListView(
      children: [
        for (final bookmark in _bookmarks)
          ListTile(
            title: Text(bookmark.title),
            subtitle: Text(bookmark.url.path),
            onTap: () => _openWebsite(bookmark.url),
            trailing: IconButton(
              tooltip: 'Remove saved design',
              onPressed: _saving
                  ? null
                  : () => _changeBookmarks(remove: bookmark.url),
              icon: const Icon(Icons.bookmark_remove_outlined),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: _showingWebsite,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop && !_showingWebsite) _select(CustomerTab.home);
    },
    child: Scaffold(
      appBar: switch (_tab) {
        CustomerTab.explore => AppBar(
          title: PopupMenuButton<Uri>(
            tooltip: 'Browse website sections',
            onSelected: _openWebsite,
            itemBuilder: (_) => [
              PopupMenuItem(
                value: CustomerConfig.products,
                child: const Text('Products'),
              ),
              PopupMenuItem(
                value: CustomerConfig.projects,
                child: const Text('Projects'),
              ),
              PopupMenuItem(
                value: CustomerConfig.contact,
                child: const Text('Contact'),
              ),
            ],
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [Text('Explore'), Icon(Icons.arrow_drop_down)],
            ),
          ),
          actions: [
            IconButton(
              tooltip: 'Save page',
              onPressed: _saving || _reading ? null : () => _changeBookmarks(),
              icon: const Icon(Icons.bookmark_add_outlined),
            ),
          ],
        ),
        CustomerTab.saved => AppBar(title: const Text('Saved designs')),
        CustomerTab.more => AppBar(title: const Text('More')),
        _ => null,
      },
      body: IndexedStack(
        index: _showingWebsite ? 0 : _tab.index - 1,
        children: [
          widget.website ??
              WebViewScreen(key: _website, backEnabled: _showingWebsite),
          CustomerRequestForm(
            appointment: true,
            preferences: _preferences,
            editPreferences: _editPreferences,
            openContactPage: () => _openWebsite(CustomerConfig.contact),
          ),
          _saved(),
          _more(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab.index,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
        onDestinationSelected: (index) => _select(CustomerTab.values[index]),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_outlined),
            label: 'Appointments',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            label: 'Saved',
          ),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: 'More'),
        ],
      ),
    ),
  );
}
