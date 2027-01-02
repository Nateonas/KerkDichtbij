import 'package:material_ui/material_ui.dart';

import 'accessible_button.dart';
import 'back_handler.dart';
import 'church_favorite.dart';
import 'favorite_churches_controller.dart';
import 'favorites_screen.dart';
import 'web_view_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.favorites});

  final FavoriteChurchesController favorites;

  void _openPlatform(BuildContext context, ChurchPlatform platform) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => WebViewScreen(
          platform: platform,
          initialUrl: platform.homeUrl,
          favorites: favorites,
        ),
      ),
    );
  }

  void _openFavorites(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => FavoritesScreen(favorites: favorites),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: favorites,
      builder: (context, child) {
        final favoriteCount = favorites.favorites.length;
        final favoriteLabel = favoriteCount == 1
            ? '1 bewaarde pagina'
            : "$favoriteCount bewaarde pagina's";
        return BackHandler(
          child: Scaffold(
            appBar: AppBar(title: const Text('KerkDichtbij')),
            body: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isTv = constraints.maxWidth >= 1200;
                  final isTablet = constraints.maxWidth >= 700;
                  final spacing = isTv ? 24.0 : 16.0;
                  final horizontalPadding = isTv ? 48.0 : 24.0;
                  final availableWidth =
                      constraints.maxWidth - horizontalPadding * 2;
                  final cardWidth = isTv
                      ? (availableWidth - spacing * 2) / 3
                      : isTablet
                      ? (availableWidth - spacing) / 2
                      : availableWidth;
                  return SingleChildScrollView(
                    padding: EdgeInsets.all(horizontalPadding),
                    child: FocusTraversalGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Kerkdiensten thuis',
                            style: isTv
                                ? Theme.of(context).textTheme.headlineMedium
                                : Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Kies een website of open je bewaarde pagina's.",
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                          SizedBox(height: horizontalPadding),
                          Wrap(
                            spacing: spacing,
                            runSpacing: spacing,
                            children: [
                              SizedBox(
                                width: cardWidth,
                                child: AccessibleButton(
                                  label: 'Kerkomroep',
                                  description: 'Live kijken en luisteren',
                                  icon: Icons.church,
                                  large: isTv,
                                  autofocus: true,
                                  onPressed: () => _openPlatform(
                                    context,
                                    ChurchPlatform.kerkomroep,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: cardWidth,
                                child: AccessibleButton(
                                  label: 'Kerkdienstgemist',
                                  description: 'Live en archieven',
                                  icon: Icons.live_tv,
                                  large: isTv,
                                  onPressed: () => _openPlatform(
                                    context,
                                    ChurchPlatform.kerkdienstgemist,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: cardWidth,
                                child: AccessibleButton(
                                  label: "Bewaarde pagina's",
                                  description: favoriteLabel,
                                  icon: Icons.favorite_border,
                                  large: isTv,
                                  onPressed: () => _openFavorites(context),
                                ),
                              ),
                            ],
                          ),
                          if (isTv) ...[
                            const SizedBox(height: 32),
                            Text(
                              'Bediening: gebruik de pijltjes om te navigeren en OK om te openen.',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                          ],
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
