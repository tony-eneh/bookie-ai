import 'package:bookie_ai/core/analytics/analytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  bool start({
    String key = 'phc_test',
    bool release = true,
    bool forceOn = false,
    bool isWeb = false,
    TargetPlatform platform = TargetPlatform.android,
  }) =>
      Analytics.shouldStart(
        key: key,
        release: release,
        forceOn: forceOn,
        isWeb: isWeb,
        platform: platform,
      );

  test('starts in Android and iOS release builds', () {
    expect(start(), isTrue);
    expect(start(platform: TargetPlatform.iOS), isTrue);
  });

  test('stays off in debug unless POSTHOG_ENABLED is set', () {
    expect(start(release: false), isFalse);
    expect(start(release: false, forceOn: true), isTrue);
  });

  test('stays off without a key, on web and on desktop', () {
    expect(start(key: ''), isFalse);
    expect(start(isWeb: true), isFalse);
    expect(start(platform: TargetPlatform.linux), isFalse);
    expect(start(platform: TargetPlatform.windows), isFalse);
  });

  test('test runs send nothing', () {
    expect(Analytics.enabled, isFalse);
  });
}
