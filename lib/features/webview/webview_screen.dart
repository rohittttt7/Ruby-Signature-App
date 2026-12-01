import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/app_constants.dart';
import '../../core/contact_launcher.dart';
import '../saved_designs/bookmark_store.dart';
import '../splash/splash_screen.dart';
import 'website_navigation.dart';

enum _PageState { loading, ready, failed }

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({this.backEnabled = true, super.key});

  final bool backEnabled;

  @override
  State<WebViewScreen> createState() => WebViewScreenState();
}

class WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  Uri _page = websiteHome;
  Uri _lastReadyPage = websiteHome;
  _PageState _state = _PageState.loading;
  Timer? _loadTimer;
  double? _progress;
  bool _controllerReady = false;
  bool _pageStarted = false;
  bool _hasLoadedPage = false;
  bool _canGoBack = false;
  bool _handlingBack = false;
  int _historyCheck = 0;
  int _navigation = 0;
  late final Future<void> _initialLoad;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController();
    _initialLoad = _load(websiteHome);
    unawaited(_initialLoad);
  }

  Future<void> openPage(Uri uri) async {
    if (classifyWebsiteUrl(uri) != WebsiteDestination.internal) return;
    await _initialLoad;
    if (!mounted || (_page == uri && _state != _PageState.failed)) return;
    await _load(uri);
  }

  Future<DesignBookmark?> currentBookmark() async {
    if (_state != _PageState.ready) return null;
    final page = _page;
    final title = await _controller.getTitle() ?? '';
    return mounted && _state == _PageState.ready && page == _page
        ? DesignBookmark.fromPage(page, title)
        : null;
  }

  @override
  void dispose() {
    _loadTimer?.cancel();
    super.dispose();
  }

  Future<void> _load(Uri uri) async {
    _beginLoad(uri, started: false);
    try {
      if (!_controllerReady) {
        await _controller.setBackgroundColor(const Color(0xFFF9F4ED));
        await _controller.setJavaScriptMode(JavaScriptMode.unrestricted);
        await _controller.setNavigationDelegate(
          NavigationDelegate(
            onNavigationRequest: _onNavigationRequest,
            onPageStarted: _onPageStarted,
            onProgress: _onProgress,
            onPageFinished: (url) => unawaited(_onPageFinished(url)),
            onUrlChange: (change) {
              final uri = Uri.tryParse(change.url ?? '');
              if (mounted &&
                  classifyWebsiteUrl(uri) == WebsiteDestination.internal) {
                if (_state == _PageState.ready) {
                  _page = _lastReadyPage = uri!;
                } else if (_state == _PageState.loading && _pageStarted) {
                  _page = uri!;
                }
              }
              unawaited(_refreshHistory());
            },
            onWebResourceError: (error) {
              if (error.isForMainFrame == true) {
                _onMainFrameError(Uri.tryParse(error.url ?? ''));
              }
            },
            onHttpError: (error) {
              // The Android plugin exposes the URL for HTTP errors, including
              // subresource errors. Only replace the pending document.
              final uri = error.request?.uri;
              if (_state == _PageState.loading &&
                  uri?.removeFragment() == _page.removeFragment()) {
                _fail();
              }
            },
          ),
        );
        _controllerReady = true;
      }
      if (mounted && _state == _PageState.loading) {
        await _controller.loadRequest(uri);
      }
    } on PlatformException {
      _fail();
    }
  }

  void _beginLoad(Uri uri, {required bool started}) {
    _loadTimer?.cancel();
    _navigation++;
    setState(() {
      _page = uri;
      _state = _PageState.loading;
      _pageStarted = started;
      _progress = null;
    });
    _loadTimer = Timer(const Duration(seconds: 35), _fail);
  }

  void _onPageStarted(String url) {
    if (!mounted) return;
    final uri = Uri.tryParse(url);
    final destination = classifyWebsiteUrl(uri);
    if (destination == WebsiteDestination.internal) {
      _beginLoad(uri!, started: true);
    } else if (uri?.scheme != 'chrome-error' && url != 'about:blank') {
      // Android may bypass the navigation delegate for a top-level POST.
      _page = _lastReadyPage;
      _fail();
    }
    unawaited(_refreshHistory());
  }

  void _onProgress(int progress) {
    if (!mounted || _state != _PageState.loading || !_pageStarted) return;
    setState(() => _progress = progress.clamp(0, 100) / 100);
  }

  Future<void> _onPageFinished(String url) async {
    if (!mounted) return;
    unawaited(_refreshHistory());
    final uri = Uri.tryParse(url)?.removeFragment();
    if (_state != _PageState.loading ||
        !_pageStarted ||
        classifyWebsiteUrl(uri) != WebsiteDestination.internal) {
      return;
    }
    final navigation = _navigation;
    try {
      final current = Uri.tryParse(await _controller.currentUrl() ?? '');
      if (!mounted ||
          _state != _PageState.loading ||
          navigation != _navigation ||
          current?.removeFragment() != uri) {
        return;
      }
      _loadTimer?.cancel();
      setState(() {
        _page = _lastReadyPage = current!;
        _hasLoadedPage = true;
        _state = _PageState.ready;
      });
    } on PlatformException {
      if (navigation == _navigation) _fail();
    }
  }

  void _onMainFrameError(Uri? uri) {
    if (uri == null ||
        !uri.hasScheme ||
        uri.removeFragment() == _page.removeFragment()) {
      _fail();
    }
  }

  void _fail() {
    if (!mounted) return;
    _loadTimer?.cancel();
    setState(() => _state = _PageState.failed);
    unawaited(_refreshHistory());
  }

  NavigationDecision _onNavigationRequest(NavigationRequest request) {
    final uri = Uri.tryParse(request.url);
    final destination = classifyWebsiteUrl(uri);
    if (!request.isMainFrame) {
      // HTTPS frames can support site content. Subframes cannot open apps.
      return uri?.scheme == 'https' && destination != WebsiteDestination.blocked
          ? NavigationDecision.navigate
          : NavigationDecision.prevent;
    }
    if (destination == WebsiteDestination.internal) {
      return NavigationDecision.navigate;
    }
    if (destination == WebsiteDestination.external) {
      if (_hasLoadedPage) {
        unawaited(_openExternal(uri!));
      } else {
        _fail();
      }
    } else if (_hasLoadedPage) {
      _showLinkMessage('This link can’t be opened securely.');
    }
    return NavigationDecision.prevent;
  }

  Future<void> _openExternal(Uri uri) async {
    if (await _launchExternal(uri)) return;
    final fallback = whatsappWebFallback(uri);
    if (fallback != null && mounted && await _launchExternal(fallback)) return;
    _showLinkMessage('No app is available to open this link.');
  }

  Future<bool> _launchExternal(Uri uri) async {
    return openContactLink(uri);
  }

  void _showLinkMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _refreshHistory() async {
    if (!mounted || !_controllerReady) return;
    final check = ++_historyCheck;
    try {
      final canGoBack = await _controller.canGoBack();
      if (mounted && check == _historyCheck && _canGoBack != canGoBack) {
        setState(() => _canGoBack = canGoBack);
      }
    } on PlatformException {
      // A closing platform view may no longer be able to report its history.
    }
  }

  Future<void> _goBack() async {
    if (_handlingBack) return;
    _handlingBack = true;
    try {
      if (await _controller.canGoBack()) {
        if (mounted) {
          await _controller.goBack();
        }
      } else if (mounted) {
        await SystemNavigator.pop();
      }
    } on PlatformException {
      _fail();
    } finally {
      _handlingBack = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final failed = _state == _PageState.failed;
    final showSplash = !_hasLoadedPage && !failed;
    return PopScope(
      canPop: !widget.backEnabled || !_canGoBack,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && widget.backEnabled && _canGoBack) unawaited(_goBack());
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(
                excluding: showSplash || failed,
                child: IgnorePointer(
                  ignoring: showSplash || failed,
                  child: WebViewWidget(controller: _controller),
                ),
              ),
              if (showSplash)
                SplashScreen(progress: _progress)
              else if (failed)
                _WebsiteError(onRetry: () => unawaited(_load(_page)))
              else if (_state == _PageState.loading)
                Align(
                  alignment: Alignment.topCenter,
                  child: LinearProgressIndicator(
                    value: _progress,
                    semanticsLabel: 'Loading website',
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebsiteError extends StatelessWidget {
  const _WebsiteError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.colorScheme.surface,
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.public_off,
                  size: 36,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 16),
                Text(
                  'Website unavailable',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Check your internet connection and try again in a moment.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                FilledButton(onPressed: onRetry, child: const Text('Retry')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
