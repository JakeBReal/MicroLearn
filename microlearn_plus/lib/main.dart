import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/achievements_manager.dart';
import 'core/daily_lessons_manager.dart';
import 'core/progress_manager.dart';
import 'core/settings_manager.dart';
import 'core/user_manager.dart';

import 'features/admin/admin_dashboard_screen.dart';

import 'features/auth/auth_gate.dart';
import 'features/learn/lesson_detail_screen.dart';
import 'features/learn/quiz_screen.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MicroLearnApp());
}

class MicroLearnApp extends StatelessWidget {
  const MicroLearnApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsManager>(
          create: (_) => SettingsManager(),
        ),
        ChangeNotifierProvider<UserManager>(create: (_) => UserManager()),
        ChangeNotifierProvider<ProgressManager>(
          create: (_) => ProgressManager(),
        ),
        ChangeNotifierProvider<AchievementsManager>(
          create: (_) => AchievementsManager(),
        ),
        ChangeNotifierProvider<DailyLessonsManager>(
          create: (_) => DailyLessonsManager(),
        ),
      ],
      child: Consumer<SettingsManager>(
        builder: (context, settings, _) {
          return Builder(
            builder: (context) {
              final locale = WidgetsBinding.instance.platformDispatcher.locale;
              final brightness =
                  WidgetsBinding.instance.platformDispatcher.platformBrightness;

              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) {
                  context.read<SettingsManager>().applySystemDefaults(
                    locale,
                    brightness,
                  );
                }
              });

              return MaterialApp(
                debugShowCheckedModeBanner: false,
                title: 'MicroLearn+',
                theme: ThemeData(
                  brightness: Brightness.light,
                  useMaterial3: true,
                ),
                darkTheme: ThemeData(
                  brightness: Brightness.dark,
                  useMaterial3: true,
                ),
                themeMode: settings.themeMode,
                home: const AuthGate(),
                routes: {
                  '/lesson-detail': (context) {
                    final lessonId =
                        ModalRoute.of(context)!.settings.arguments as String;
                    return LessonDetailScreen(lessonId: lessonId);
                  },
                  '/quiz': (context) {
                    final lessonId =
                        ModalRoute.of(context)!.settings.arguments as String;
                    return QuizScreen(lessonId: lessonId);
                  },
                  '/admin-dashboard': (context) => const AdminDashboardScreen(),
                },
              );
            },
          );
        },
      ),
    );
  }
}
