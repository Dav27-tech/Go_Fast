import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_app/core/config/app_config.dart';

void main() {
  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('uses localhost for browser and desktop builds', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;

    expect(AppConfig.apiBaseUrl, 'http://localhost:3000');
  });

  test('uses the Android emulator host for native Android builds', () {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;

    expect(
      AppConfig.apiBaseUrl,
      kIsWeb ? 'http://localhost:3000' : 'http://10.0.2.2:3000',
    );
  });
}
