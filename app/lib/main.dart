import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import 'background/background_sync.dart';
import 'di/providers.dart';
import 'ui/app_router.dart';
import 'ui/settings/theme_notifier.dart';
import 'ui/settings/theme_preference_ui.dart';
import 'ui/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Load settings before the first frame, so a saved dark theme never
  // flashes light on launch.
  final preferences = await SharedPreferences.getInstance();
  // Tells WorkManager which function runs the background tasks.
  if (!kIsWeb) await Workmanager().initialize(callbackDispatcher);
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: const ViewTrackerApp(),
    ),
  );
}

class ViewTrackerApp extends ConsumerWidget {
  const ViewTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'ViewTracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(themePreferenceProvider).themeMode,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
