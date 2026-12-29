import 'package:flutter/foundation.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

/// Product analytics (PostHog), in the shared Joypinness project.
///
/// On in release builds only. Debug and profile builds (and `flutter test`)
/// send nothing unless built with `--dart-define=POSTHOG_ENABLED=true`.
/// `--dart-define=POSTHOG_KEY=` (blank) turns it off in any build.
///
/// Never send what people type, amounts or message content: ids, counts,
/// choices and names of things only.
abstract final class Analytics {
  /// Public project key (also in joypinness.com's web bundle).
  static const _key = String.fromEnvironment(
    'POSTHOG_KEY',
    defaultValue: 'phc_zAQd78mAkJXmKw8WfGvJ4ASMbTjExXCB8iNwpeFJSJoV',
  );
  static const _forceOn = bool.fromEnvironment('POSTHOG_ENABLED');

  static const site = 'bookie-ai.joypinness.com';
  static const surface = 'mobile';

  static bool _started = false;
  static String? _lastScreen;

  /// Whether analytics should start for this build and platform.
  @visibleForTesting
  static bool shouldStart({
    required String key,
    required bool release,
    required bool forceOn,
    required bool isWeb,
    required TargetPlatform platform,
  }) {
    if (key.isEmpty || isWeb) return false;
    if (platform != TargetPlatform.android && platform != TargetPlatform.iOS) {
      return false;
    }
    return release || forceOn;
  }

  static bool get enabled => shouldStart(
        key: _key,
        release: kReleaseMode,
        forceOn: _forceOn,
        isWeb: kIsWeb,
        platform: defaultTargetPlatform,
      );

  static Future<void> init() async {
    if (_started || !enabled) return;
    try {
      final config = PostHogConfig(_key)
        ..host = 'https://us.i.posthog.com'
        ..personProfiles = PostHogPersonProfiles.identifiedOnly
        ..captureApplicationLifecycleEvents = true
        // No session replay: screens show balances and amounts.
        ..sessionReplay = false
        ..debug = !kReleaseMode;
      await Posthog().setup(config);
      // One PostHog project holds every Joypinness product; tag this one.
      await Posthog().register('site', site);
      await Posthog().register('surface', surface);
      _started = true;
    } catch (e) {
      debugPrint('[analytics] setup failed: $e');
    }
  }

  static void capture(String event, [Map<String, Object>? properties]) {
    if (!_started) return;
    Posthog()
        .capture(eventName: event, properties: properties)
        .catchError((_) {});
  }

  /// Ties events to the signed-in user. Only the user id is sent.
  static void identify(String userId) {
    if (!_started || userId.isEmpty) return;
    Posthog().identify(userId: userId).catchError((_) {});
  }

  static void reset() {
    if (!_started) return;
    Posthog().reset().catchError((_) {});
  }

  /// [path] is the route pattern (`/accounts/:id`), never a filled-in URL.
  static void screen(String path) {
    if (!_started || path.isEmpty || path == _lastScreen) return;
    _lastScreen = path;
    Posthog().screen(screenName: path).catchError((_) {});
  }
}
