import 'package:material_ui/material_ui.dart';

import 'accessible_button.dart';
import 'back_handler.dart';
import 'church_favorite.dart';
import 'favorite_churches_controller.dart';
import 'web_view_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key, required this.favorites});

  final FavoriteChurchesController favorites;

  void _openFavorite(BuildContext context, ChurchFavorite favorite) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => WebViewScreen(
          platform: favorite.platform,
          initialUrl: favorite.url,
          favorites: favorites,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: favorites,
      builder: (context, child) {
        final items = favorites.favorites;
        return BackHandler(
          child: Scaffold(
            appBar: AppBar(title: const Text("Bewaarde pagina's")),
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isTv = constraints.maxWidth >= 1200;
                  if (items.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.favorite_border, size: 64),
                            const SizedBox(height: 16),
                            Text(
                              "Nog geen pagina's bewaard",
                              style: Theme.of(context).textTheme.headlineSmall,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Open een pagina en tik op het hartje in de balk.",
                              style: Theme.of(context).textTheme.bodyLarge,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 24),
                            AccessibleButton(
                              label: 'Naar startscreen',
                              icon: Icons.home,
                              autofocus: true,
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(isTv ? 48 : 24),
                    child: FocusTraversalGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            "Bewaarde pagina's",
                            style: isTv
                                ? Theme.of(context).textTheme.headlineMedium
                                : Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 24),
                          ...items.asMap().entries.map((entry) {
                            final index = entry.key;
                            final favorite = entry.value;
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 16),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: AccessibleButton(
                                      label: favorite.name,
                                      description: favorite.platform.label,
                                      icon: Icons.church,
                                      large: isTv,
                                      autofocus: index == 0,
                                      onPressed: () =>
                                          _openFavorite(context, favorite),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  AccessibleButton(
                                    label: 'Verwijder',
                                    icon: Icons.delete_outline,
                                    compact: true,
                                    onPressed: () {
                                      favorites.remove(favorite.url);
                                    },
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
