import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import 'back_handler.dart';
import 'church_favorite.dart';
import 'favorite_churches_controller.dart';

class WebViewScreen extends StatefulWidget {
  const WebViewScreen({
    super.key,
    required this.platform,
    required this.initialUrl,
    required this.favorites,
  });

  final ChurchPlatform platform;
  final String initialUrl;
  final FavoriteChurchesController favorites;

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  static const String _titleScript = """
    (() => {
      const heading = document.querySelector('h1');
      const meta = document.querySelector('meta[property="og:title"]');
      return (heading && heading.textContent.trim()) ||
        (meta && meta.content.trim()) ||
        document.title || '';
    })();
  """;

  late final WebViewController _controller;
  String _currentUrl = '';
  String _pageTitle = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _currentUrl = widget.initialUrl;
    _pageTitle = widget.platform.label;
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (request) {
            if (request.url == 'about:blank') {
              return NavigationDecision.navigate;
            }
            final uri = Uri.tryParse(request.url);
            if (uri != null &&
                uri.scheme == 'https' &&
                widget.platform.allowsHost(uri.host)) {
              return NavigationDecision.navigate;
            }
            if (request.isMainFrame &&
                uri != null &&
                (uri.scheme == 'http' || uri.scheme == 'https')) {
              unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
            }
            return NavigationDecision.prevent;
          },
          onPageStarted: (url) {
            if (!mounted) {
              return;
            }
            setState(() {
              _currentUrl = url;
              _isLoading = true;
            });
          },
          onPageFinished: (url) => unawaited(_handlePageFinished(url)),
          onUrlChange: (change) {
            final url = change.url;
            if (url == null || !mounted) {
              return;
            }
            setState(() => _currentUrl = url);
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.initialUrl));
  }

  Future<String> _readCurrentUrl() async {
    final result = await _controller.runJavaScriptReturningResult(
      'window.location.href',
    );
    return result is String && result.isNotEmpty ? result : _currentUrl;
  }

  Future<String> _readCurrentTitle() async {
    final result = await _controller.runJavaScriptReturningResult(_titleScript);
    return result is String && result.trim().isNotEmpty
        ? result.trim()
        : _pageTitle;
  }

  Future<void> _handlePageFinished(String url) async {
    var currentUrl = url;
    var currentTitle = _pageTitle;
    try {
      currentUrl = await _readCurrentUrl();
      currentTitle = await _readCurrentTitle();
    } on Exception {
      final title = await _controller.getTitle();
      currentTitle = title == null || title.trim().isEmpty
          ? widget.platform.label
          : title;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _currentUrl = currentUrl;
      _pageTitle = currentTitle;
      _isLoading = false;
    });
  }

  ChurchFavorite? _favoriteFrom(String url, String title) {
    final normalizedUrl = normalizePageUrl(url, widget.platform);
    if (normalizedUrl == null) {
      return null;
    }
    return ChurchFavorite.fromPage(
      name: title,
      url: normalizedUrl,
      platform: widget.platform,
    );
  }

  bool get _isCurrentFavoriteSaved {
    final url = normalizePageUrl(_currentUrl, widget.platform);
    return url != null && widget.favorites.isUrlSaved(url);
  }

  Future<void> _toggleFavorite() async {
    var currentUrl = _currentUrl;
    var currentTitle = _pageTitle;
    try {
      currentUrl = await _readCurrentUrl();
      currentTitle = await _readCurrentTitle();
    } on Exception {
      currentUrl = _currentUrl;
      currentTitle = _pageTitle;
    }
    final favorite = _favoriteFrom(currentUrl, currentTitle);
    if (favorite == null) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Deze pagina kan niet worden bewaard.')),
      );
      return;
    }
    final saved = await widget.favorites.toggle(favorite);
    if (!mounted) {
      return;
    }
    setState(() {
      _currentUrl = currentUrl;
      _pageTitle = currentTitle;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(saved ? 'Pagina bewaard' : 'Pagina verwijderd')),
    );
  }

  void _openExternally() {
    final uri = Uri.tryParse(_currentUrl);
    if (uri != null) {
      unawaited(launchUrl(uri, mode: LaunchMode.externalApplication));
    }
  }

  void _goHome() {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return BackHandler(
      child: Scaffold(
        appBar: AppBar(
          title: Text(_pageTitle, overflow: TextOverflow.ellipsis),
          actions: [
            IconButton(
              icon: Icon(
                _isCurrentFavoriteSaved
                    ? Icons.favorite
                    : Icons.favorite_border,
              ),
              tooltip: _isCurrentFavoriteSaved
                  ? "Verwijder uit bewaarde pagina's"
                  : 'Bewaar deze pagina',
              onPressed: _toggleFavorite,
            ),
            IconButton(
              icon: const Icon(Icons.open_in_browser),
              tooltip: 'Open in browser',
              onPressed: _openExternally,
            ),
            IconButton(
              icon: const Icon(Icons.home),
              tooltip: 'Naar startscreen',
              onPressed: _goHome,
            ),
          ],
        ),
        body: Column(
          children: [
            if (_isLoading) const LinearProgressIndicator(),
            Expanded(child: WebViewWidget(controller: _controller)),
          ],
        ),
      ),
    );
  }
}
