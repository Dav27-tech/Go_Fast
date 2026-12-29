import 'package:flutter/foundation.dart';

class AppConfig {
  const AppConfig._();

  static const _apiBaseUrlOverride = String.fromEnvironment('API_BASE_URL');

  static String get apiBaseUrl {
    if (_apiBaseUrlOverride.isNotEmpty) return _apiBaseUrlOverride;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000';
    }
    return 'http://localhost:3000';
  }

  /// A raster XYZ tile URL supplied by the chosen map provider.
  /// Use `{key}` as a placeholder when [mapApiKey] must be inserted in it.
  static const mapTileUrl = String.fromEnvironment('MAP_TILE_URL');
  static const mapApiKey = String.fromEnvironment('MAP_API_KEY');
  static const mapAttribution = String.fromEnvironment('MAP_ATTRIBUTION');

  static String? get resolvedMapTileUrl {
    final tileUrl = mapTileUrl.trim();
    if (tileUrl.isEmpty || mapAttribution.trim().isEmpty) return null;
    return tileUrl.replaceAll('{key}', Uri.encodeQueryComponent(mapApiKey));
  }
}
