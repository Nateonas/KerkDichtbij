enum ChurchPlatform { kerkomroep, kerkdienstgemist }

extension ChurchPlatformDetails on ChurchPlatform {
  String get label => switch (this) {
    ChurchPlatform.kerkomroep => 'Kerkomroep',
    ChurchPlatform.kerkdienstgemist => 'Kerkdienstgemist',
  };

  String get domain => switch (this) {
    ChurchPlatform.kerkomroep => 'kerkomroep.nl',
    ChurchPlatform.kerkdienstgemist => 'kerkdienstgemist.nl',
  };

  String get homeUrl => switch (this) {
    ChurchPlatform.kerkomroep => 'https://www.kerkomroep.nl/',
    ChurchPlatform.kerkdienstgemist => 'https://kerkdienstgemist.nl/',
  };

  bool allowsHost(String host) {
    final normalized = host.toLowerCase();
    return normalized == domain || normalized == 'www.$domain';
  }
}

String? normalizeChurchPageUrl(String rawUrl, ChurchPlatform platform) {
  final uri = Uri.tryParse(rawUrl);
  if (uri == null || uri.scheme != 'https' || !platform.allowsHost(uri.host)) {
    return null;
  }

  final match = switch (platform) {
    ChurchPlatform.kerkomroep => RegExp(
      r'^/kerken/([^/]+)',
    ).firstMatch(uri.path),
    ChurchPlatform.kerkdienstgemist => RegExp(
      r'^/stations/([^/]+)',
    ).firstMatch(uri.path),
  };
  final id = match?.group(1);
  if (id == null || id.isEmpty) {
    return null;
  }

  return switch (platform) {
    ChurchPlatform.kerkomroep => 'https://www.kerkomroep.nl/kerken/$id',
    ChurchPlatform.kerkdienstgemist =>
      'https://kerkdienstgemist.nl/stations/$id',
  };
}

class ChurchFavorite {
  const ChurchFavorite({
    required this.name,
    required this.platform,
    required this.url,
  });

  final String name;
  final ChurchPlatform platform;
  final String url;

  factory ChurchFavorite.fromPage({
    required String name,
    required String url,
    required ChurchPlatform platform,
  }) {
    final normalizedUrl = normalizeChurchPageUrl(url, platform);
    if (normalizedUrl == null) {
      throw const FormatException('Alleen kerkpagina’s kunnen worden bewaard.');
    }
    final trimmedName = name.trim();
    return ChurchFavorite(
      name: trimmedName.isEmpty ? platform.label : trimmedName,
      platform: platform,
      url: normalizedUrl,
    );
  }

  factory ChurchFavorite.fromJson(Map<String, dynamic> json) {
    final platformName = json['platform'] as String?;
    final platform = ChurchPlatform.values.firstWhere(
      (value) => value.name == platformName,
      orElse: () => throw const FormatException('Onbekend platform.'),
    );
    return ChurchFavorite.fromPage(
      name: json['name'] as String? ?? '',
      url: json['url'] as String? ?? '',
      platform: platform,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'platform': platform.name,
    'url': url,
  };

  @override
  bool operator ==(Object other) {
    return other is ChurchFavorite && other.url == url;
  }

  @override
  int get hashCode => url.hashCode;
}
