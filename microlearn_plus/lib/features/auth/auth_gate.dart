import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/auth_service.dart';
import '../../core/user_manager.dart';
import '../../core/user_profile_service.dart';
import '../admin/admin_home_screen.dart';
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

        return FutureBuilder<Map<String, dynamic>>(
          future: _syncUser(context, firebaseUser),
          builder: (context, syncSnapshot) {
            if (syncSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            if (syncSnapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Error cargando el perfil del usuario:\n${syncSnapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            }

            final profile = syncSnapshot.data ?? {};
            final onboardingCompleted =
                (profile['onboardingCompleted'] ?? false) == true;
            final role = (profile['role'] ?? 'user').toString().trim();

            if (!onboardingCompleted) {
              return const OnboardingScreen();
            }

            if (role == 'admin') {
              return const AdminHomeScreen();
            }

            return const DashboardScreen();
          },
        );
      },
    );
  }

  Future<Map<String, dynamic>> _syncUser(
    BuildContext context,
    User firebaseUser,
  ) async {
    final profileService = UserProfileService();

    await profileService.ensureUserProfile(firebaseUser);
    final profile = await profileService.getUserProfile(firebaseUser.uid) ?? {};

    if (!context.mounted) return profile;

    final profileName = (profile['name'] ?? '').toString().trim();
    final profileEmail = (profile['email'] ?? '').toString().trim();
    final profilePhotoUrl = (profile['photoUrl'] ?? '').toString().trim();
    final profileRole = (profile['role'] ?? 'user').toString().trim();

    final authName = (firebaseUser.displayName ?? '').trim();
    final authEmail = (firebaseUser.email ?? '').trim();
    final authPhotoUrl = (firebaseUser.photoURL ?? '').trim();

    final resolvedName = profileName.isNotEmpty ? profileName : authName;
    final resolvedEmail = profileEmail.isNotEmpty ? profileEmail : authEmail;
    final resolvedPhotoUrl = profilePhotoUrl.isNotEmpty
        ? profilePhotoUrl
        : authPhotoUrl;

    final provider = firebaseUser.providerData.isNotEmpty
        ? firebaseUser.providerData.last.providerId
        : 'password';

    context.read<UserManager>().syncFromAuth(
      uid: firebaseUser.uid,
      email: resolvedEmail,
      name: resolvedName,
      provider: provider,
      photoUrl: resolvedPhotoUrl,
    );

    context.read<UserManager>().syncProfile(
      interests: List<String>.from(profile['interests'] ?? const []),
      preferredLevel: (profile['preferredLevel'] ?? 'Básico').toString(),
      learningGoal: (profile['learningGoal'] ?? 'Aprender desde cero')
          .toString(),
      dailyMinutesGoal: ((profile['dailyMinutesGoal'] ?? 10) as num).toInt(),
      onboardingCompleted: (profile['onboardingCompleted'] ?? false) == true,
      role: profileRole.isEmpty ? 'user' : profileRole,
      photoUrl: resolvedPhotoUrl,
    );

    return {
      ...profile,
      'name': resolvedName,
      'email': resolvedEmail,
      'photoUrl': resolvedPhotoUrl,
      'role': profileRole.isEmpty ? 'user' : profileRole,
    };
  }
}
