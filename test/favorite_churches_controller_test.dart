import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:kerk_dichtbij/church_favorite.dart';
import 'package:kerk_dichtbij/favorite_churches_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('favorieten worden lokaal opgeslagen en kunnen worden verwijderd', () async {
    final preferences = await SharedPreferences.getInstance();
    final controller = FavoriteChurchesController(preferences);
    final favorite = ChurchFavorite.fromPage(
      name: 'Oude Kerk Ede',
      url:
          'https://kerkdienstgemist.nl/stations/1905-Oude-Kerk-Ede/events/live',
      platform: ChurchPlatform.kerkdienstgemist,
    );

    expect(
      favorite.url,
      'https://kerkdienstgemist.nl/stations/1905-Oude-Kerk-Ede',
    );
    expect(await controller.toggle(favorite), isTrue);
    expect(controller.favorites, hasLength(1));

    final restored = FavoriteChurchesController(
      await SharedPreferences.getInstance(),
    );
    expect(restored.isSaved(favorite), isTrue);
    expect(await restored.toggle(favorite), isFalse);
    expect(restored.favorites, isEmpty);
  });
}
