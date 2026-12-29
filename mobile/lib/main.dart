import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:bookie_ai/app.dart';
import 'package:bookie_ai/core/analytics/analytics.dart';
import 'package:bookie_ai/data/services/sms_background.dart';
import 'package:bookie_ai/data/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Local env file is optional; fall back to defaults and dart-defines.
  await dotenv.load(
    fileName: 'assets/env/.env',
    isOptional: true,
  );

  await Hive.initFlutter();

  final storageService = StorageService();
  await storageService.init();

  // Background bank-SMS scans (Android); a no-op until SMS reading is on.
  try {
    await SmsBackground.initialize();
  } catch (_) {
    // Platforms without WorkManager.
  }

  // Release builds only (see Analytics); never blocks the app on failure.
  await Analytics.init();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF242540),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  runApp(
    ProviderScope(
      overrides: [
        storageServiceProvider.overrideWithValue(storageService),
      ],
      child: const BookieApp(),
    ),
  );
}
