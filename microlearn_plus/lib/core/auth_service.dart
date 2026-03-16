import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<UserCredential> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;

    if (user == null) {
      throw FirebaseAuthException(
        code: 'user-null',
        message: 'No se pudo crear el usuario correctamente.',
      );
    }

    await user.updateDisplayName(name.trim());
    await user.reload();

    return credential;
  }

  Future<UserCredential> signInWithGoogle() async {
    if (!kIsWeb) {
      throw FirebaseAuthException(
        code: 'unsupported-platform',
        message: 'Google login is configured for web in this project.',
      );
    }

    final provider = GoogleAuthProvider();
    provider.setCustomParameters({'prompt': 'select_account'});

    try {
      return await _auth.signInWithPopup(provider);
    } on FirebaseAuthException {
      rethrow;
    } catch (_) {
      throw FirebaseAuthException(
        code: 'google-sign-in-failed',
        message: 'Falló el inicio de sesión con Google.',
      );
    }
  }

  Future<UserCredential> signInWithFacebook() async {
    if (!kIsWeb) {
      throw FirebaseAuthException(
        code: 'unsupported-platform',
        message: 'Facebook login is configured for web in this project.',
      );
    }

    final provider = FacebookAuthProvider();
    provider.addScope('email');
    provider.setCustomParameters({'display': 'popup'});

    try {
      return await _auth.signInWithPopup(provider);
    } on FirebaseAuthException {
      rethrow;
    } catch (_) {
      throw FirebaseAuthException(
        code: 'facebook-sign-in-failed',
        message: 'Falló el inicio de sesión con Facebook.',
      );
    }
  }

  Future<UserCredential> signInWithGithub() async {
    if (!kIsWeb) {
      throw FirebaseAuthException(
        code: 'unsupported-platform',
        message: 'GitHub login is configured for web in this project.',
      );
    }

    final provider = GithubAuthProvider();
    provider.addScope('read:user');
    provider.addScope('user:email');

    try {
      return await _auth.signInWithPopup(provider);
    } on FirebaseAuthException {
      rethrow;
    } catch (_) {
      throw FirebaseAuthException(
        code: 'github-sign-in-failed',
        message: 'Falló el inicio de sesión con GitHub.',
      );
    }
  }

  Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> signOut() => _auth.signOut();
}
