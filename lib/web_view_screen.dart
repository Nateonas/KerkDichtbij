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
        ),
      )
      ..loadRequest(Uri.parse(widget.initialUrl));
  }

  Future<void> _handlePageFinished(String url) async {
    final title = await _controller.getTitle();
    if (!mounted) {
      return;
    }
    setState(() {
      _currentUrl = url;
      _pageTitle = title == null || title.trim().isEmpty
          ? widget.platform.label
          : title;
      _isLoading = false;
    });
  }

  ChurchFavorite? get _currentFavorite {
    final url = normalizeChurchPageUrl(_currentUrl, widget.platform);
    if (url == null) {
      return null;
    }
    return ChurchFavorite.fromPage(
      name: _pageTitle,
      url: url,
      platform: widget.platform,
    );
  }

  bool get _isCurrentFavoriteSaved {
    final url = normalizeChurchPageUrl(_currentUrl, widget.platform);
    return url != null && widget.favorites.isUrlSaved(url);
  }

  Future<void> _toggleFavorite() async {
    final favorite = _currentFavorite;
    if (favorite == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Alleen kerkpagina’s kunnen worden bewaard.'),
        ),
      );
      return;
    }
    final saved = await widget.favorites.toggle(favorite);
    if (!mounted) {
      return;
    }
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved ? 'Bewaard in Mijn kerken' : 'Verwijderd uit Mijn kerken',
        ),
      ),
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
                  ? 'Verwijder uit Mijn kerken'
                  : 'Bewaar in Mijn kerken',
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
