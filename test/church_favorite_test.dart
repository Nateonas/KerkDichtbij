import 'package:flutter_test/flutter_test.dart';

import 'package:kerk_dichtbij/church_favorite.dart';

void main() {
  group('normalizeChurchPageUrl', () {
    test('normaliseert een Kerkomroep-kerkpagina', () {
      expect(
        normalizeChurchPageUrl(
          'https://www.kerkomroep.nl/kerken/10769?foo=bar',
          ChurchPlatform.kerkomroep,
        ),
        'https://www.kerkomroep.nl/kerken/10769',
      );
    });

    test('normaliseert een Kerkdienstgemist-stationpagina', () {
      expect(
        normalizeChurchPageUrl(
          'https://kerkdienstgemist.nl/stations/1905-Oude-Kerk-Ede/events/live',
          ChurchPlatform.kerkdienstgemist,
        ),
        'https://kerkdienstgemist.nl/stations/1905-Oude-Kerk-Ede',
      );
    });

    test('weigert een extern host', () {
      expect(
        normalizeChurchPageUrl(
          'https://example.com/kerken/10769',
          ChurchPlatform.kerkomroep,
        ),
        isNull,
      );
    });

    test('weigert een pagina die geen kerkpagina is', () {
      expect(
        normalizeChurchPageUrl(
          'https://www.kerkomroep.nl/voor-kerken/',
          ChurchPlatform.kerkomroep,
        ),
        isNull,
      );
    });
  });

  test('JSON-round-trip behoudt de favoriet', () {
    final favorite = ChurchFavorite.fromPage(
      name: 'Oude Kerk Ede',
      url: 'https://kerkdienstgemist.nl/stations/1905-Oude-Kerk-Ede',
      platform: ChurchPlatform.kerkdienstgemist,
    );
    final restored = ChurchFavorite.fromJson(favorite.toJson());
    expect(restored, favorite);
  });
}
