import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: <String>[
      'email',
    ],
  );

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  Future<void> _saveUserToFirestore(User user) async {
  final userRef = FirebaseFirestore.instance.collection('users').doc(user.uid);
  final snapshot = await userRef.get();

  if (snapshot.exists) {
    await userRef.set({
      'email': user.email ?? '',
      'name': user.displayName ?? '',
    }, SetOptions(merge: true));
  } else {
    await userRef.set({
      'email': user.email ?? '',
      'name': user.displayName ?? '',
      'role': 'user',
    }, SetOptions(merge: true));
  }
}

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final user = credential.user;
    if (user != null) {
      await _saveUserToFirestore(user);
    }

    return credential;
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
        message: 'No se pudo crear el usuario.',
      );
    }

    await user.updateDisplayName(name.trim());
    await user.reload();

    final updatedUser = _auth.currentUser ?? user;
    await _saveUserToFirestore(updatedUser);

    return credential;
  }

  Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      final googleProvider = GoogleAuthProvider();
      final credential = await _auth.signInWithPopup(googleProvider);

      final user = credential.user;
      if (user != null) {
        await _saveUserToFirestore(user);
      }

      return credential;
    }

    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

    if (googleUser == null) {
      throw FirebaseAuthException(
        code: 'google-sign-in-cancelled',
        message: 'Inicio de sesión con Google cancelado por el usuario.',
      );
    }

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);

    final user = userCredential.user;
    if (user != null) {
      await _saveUserToFirestore(user);
    }

    return userCredential;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<UserCredential> signInWithFacebook() async {
    throw FirebaseAuthException(
      code: 'not-implemented',
      message: 'Facebook login aún no implementado.',
    );
  }

  Future<UserCredential> signInWithGithub() async {
    throw FirebaseAuthException(
      code: 'not-implemented',
      message: 'GitHub login aún no implementado.',
    );
  }

  Future<void> signOut() async {
    await _auth.signOut();

    if (!kIsWeb) {
      await _googleSignIn.signOut();
    }
  }
}