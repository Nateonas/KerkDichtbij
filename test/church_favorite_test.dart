import 'package:flutter_test/flutter_test.dart';

import 'package:kerk_dichtbij/church_favorite.dart';

void main() {
  group('normalizePageUrl', () {
    test('bewaart een Kerkomroep-kerkpagina met query', () {
      expect(
        normalizePageUrl(
          'https://www.kerkomroep.nl/kerken/10769?foo=bar#onder',
          ChurchPlatform.kerkomroep,
        ),
        'https://www.kerkomroep.nl/kerken/10769?foo=bar',
      );
    });

    test('bewaart een arbitrary pagina van Kerkdienstgemist', () {
      expect(
        normalizePageUrl(
          'https://kerkdienstgemist.nl/voor-kerken/',
          ChurchPlatform.kerkdienstgemist,
        ),
        'https://kerkdienstgemist.nl/voor-kerken/',
      );
    });

    test('bewaart een stationpagina met uitzendingen', () {
      expect(
        normalizePageUrl(
          'https://kerkdienstgemist.nl/stations/1905-Oude-Kerk-Ede/events/live',
          ChurchPlatform.kerkdienstgemist,
        ),
        'https://kerkdienstgemist.nl/stations/1905-Oude-Kerk-Ede/events/live',
      );
    });

    test('weigert een extern host', () {
      expect(
        normalizePageUrl(
          'https://example.com/kerken/10769',
          ChurchPlatform.kerkomroep,
        ),
        isNull,
      );
    });

    test('weigert een niet-https pagina', () {
      expect(
        normalizePageUrl(
          'http://www.kerkomroep.nl/kerken/10769',
          ChurchPlatform.kerkomroep,
        ),
        isNull,
      );
    });
  });

  test('JSON-round-trip behoudt de bewaarde pagina', () {
    final favorite = ChurchFavorite.fromPage(
      name: 'Oude Kerk Ede',
      url: 'https://kerkdienstgemist.nl/stations/1905-Oude-Kerk-Ede',
      platform: ChurchPlatform.kerkdienstgemist,
    );
    final restored = ChurchFavorite.fromJson(favorite.toJson());
    expect(restored, favorite);
  });
}
