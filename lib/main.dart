import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/utils/logger.dart';
import 'data/models/conversation_model.dart';
import 'data/models/message_model.dart';
import 'presentation/providers/theme_provider.dart';
import 'routing/app_router.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await _initializeHive();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  AppLogger.init();

  runApp(const ProviderScope(child: ManusApp()));
}

Future<void> _initializeHive() async {
  await Hive.initFlutter();
  Hive.registerAdapter(ConversationModelAdapter());
  Hive.registerAdapter(MessageModelAdapter());
  Hive.registerAdapter(MessageRoleAdapter());
  await Hive.openBox<ConversationModel>('conversations');
  await Hive.openBox('settings');
}

class ManusApp extends ConsumerWidget {
  const ManusApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final router = ref.watch(appRouterProvider);

    return AnimatedTheme(
      data: themeMode == ThemeMode.dark
          ? AppTheme.darkTheme
          : themeMode == ThemeMode.light
              ? AppTheme.lightTheme
              : MediaQuery.platformBrightnessOf(context) == Brightness.dark
                  ? AppTheme.darkTheme
                  : AppTheme.lightTheme,
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
      child: MaterialApp.router(
        title: 'Manus',
        debugShowCheckedModeBanner: false,
        themeMode: themeMode,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        routerConfig: router,
      ),
    );
  }
}
