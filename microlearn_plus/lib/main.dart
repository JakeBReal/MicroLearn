import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/achievements_manager.dart';
import 'core/daily_lessons_manager.dart';
import 'core/progress_manager.dart';
import 'core/settings_manager.dart';
import 'core/user_manager.dart';
import 'features/auth/login_screen.dart';
import 'features/home/dashboard_screen.dart';
import 'features/learn/lesson_detail_screen.dart';
import 'features/learn/quiz_screen.dart';

void main() {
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
      child: Consumer2<SettingsManager, UserManager>(
        builder: (context, settings, user, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'MicroLearn+',
            theme: ThemeData(brightness: Brightness.light, useMaterial3: true),
            darkTheme: ThemeData(
              brightness: Brightness.dark,
              useMaterial3: true,
            ),
            themeMode: settings.themeMode,
            initialRoute: user.isLoggedIn ? '/dashboard' : '/login',
            routes: {
              '/login': (context) => const LoginScreen(),
              '/dashboard': (context) => const DashboardScreen(),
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
            },
          );
        },
      ),
    );
  }
}
