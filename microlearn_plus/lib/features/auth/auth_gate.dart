import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth_service.dart';
import '../../core/user_manager.dart';
import '../../core/user_profile_service.dart';
import '../home/dashboard_screen.dart';
import '../onboarding/onboarding_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = AuthService();

    return StreamBuilder<User?>(
      stream: authService.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final firebaseUser = snapshot.data;

        if (firebaseUser == null) {
          context.read<UserManager>().clearSession();
          return const LoginScreen();
        }

        return FutureBuilder<bool>(
          future: _syncUser(context, firebaseUser),
          builder: (context, syncSnapshot) {
            if (syncSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            final onboardingCompleted = syncSnapshot.data ?? false;

            if (!onboardingCompleted) {
              return const OnboardingScreen();
            }

            return const DashboardScreen();
          },
        );
      },
    );
  }

  Future<bool> _syncUser(BuildContext context, User firebaseUser) async {
    final profileService = UserProfileService();

    await profileService.ensureUserProfile(firebaseUser);
    final profile = await profileService.getUserProfile(firebaseUser.uid) ?? {};

    if (!context.mounted) return false;

    final profileName = (profile['name'] ?? '').toString().trim();
    final profileEmail = (profile['email'] ?? '').toString().trim();

    final resolvedName = profileName.isNotEmpty
        ? profileName
        : ((firebaseUser.displayName ?? '').trim().isNotEmpty
              ? firebaseUser.displayName!.trim()
              : ((firebaseUser.email ?? '').contains('@')
                    ? firebaseUser.email!.split('@').first
                    : 'Usuario'));

    final resolvedEmail = profileEmail.isNotEmpty
        ? profileEmail
        : ((firebaseUser.email ?? '').trim().isNotEmpty
              ? firebaseUser.email!.trim()
              : 'usuario@microlearn.com');

    final provider = firebaseUser.providerData.isNotEmpty
        ? firebaseUser.providerData.first.providerId
        : 'password';

    context.read<UserManager>().syncFromAuth(
      uid: firebaseUser.uid,
      email: resolvedEmail,
      name: resolvedName,
      provider: provider,
    );

    context.read<UserManager>().syncProfile(
      interests: List<String>.from(profile['interests'] ?? const []),
      preferredLevel: (profile['preferredLevel'] ?? 'Básico').toString(),
      learningGoal: (profile['learningGoal'] ?? 'Aprender desde cero')
          .toString(),
      dailyMinutesGoal: (profile['dailyMinutesGoal'] ?? 10) as int,
      onboardingCompleted: (profile['onboardingCompleted'] ?? false) as bool,
    );

    return (profile['onboardingCompleted'] ?? false) as bool;
  }
}
