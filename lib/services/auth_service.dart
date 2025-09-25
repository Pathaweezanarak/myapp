import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  // ใช้ใน RootGate ได้ ถ้าต้องการ
  static Stream<User?> get authState => _auth.authStateChanges();
  static User? get currentUser => _auth.currentUser;

  static Future<UserCredential> register({
    required String email,
    required String password,
  }) {
    return _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  static Future<UserCredential> login({
    required String email,
    required String password,
  }) {
    return _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  static Future<void> logout() async {
    if (!kIsWeb) {
      // เผื่อเคยล็อกอิน Google บนอุปกรณ์
      try { await GoogleSignIn().signOut(); } catch (_) {}
    }
    await _auth.signOut();
  }

  static Future<void> sendPasswordResetEmail(String email) {
    return _auth.sendPasswordResetEmail(email: email);
  }

  // Google Sign-In (เว็บจะใช้ popup, มือถือใช้ google_sign_in)
  static Future<UserCredential> signInWithGoogle() async {
    if (kIsWeb) {
      final provider = GoogleAuthProvider()..setCustomParameters({'prompt': 'select_account'});
      return _auth.signInWithPopup(provider);
    } else {
      final GoogleSignInAccount? gUser = await GoogleSignIn().signIn();
      if (gUser == null) {
        throw FirebaseAuthException(code: 'canceled', message: 'ยกเลิกการเข้าสู่ระบบ');
      }
      final gAuth = await gUser.authentication;
      final cred = GoogleAuthProvider.credential(
        accessToken: gAuth.accessToken,
        idToken: gAuth.idToken,
      );
      return _auth.signInWithCredential(cred);
    }
  }

  // GitHub (ใช้ popup ได้เฉพาะบนเว็บ)
  static Future<UserCredential> signInWithGitHubWeb() {
    if (!kIsWeb) {
      throw FirebaseAuthException(code: 'unsupported', message: 'GitHub ใช้ popup ได้เฉพาะบนเว็บ');
    }
    final provider = GithubAuthProvider();
    return _auth.signInWithPopup(provider);
  }
}
