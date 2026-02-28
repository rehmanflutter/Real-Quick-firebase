import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // ── Sign Up ──
  Future<UserCredential?> signUp(String email, String password) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      print('SignUp Error: $e');
      return null;
    }
  }

  // ── Login ──
  Future<UserCredential?> login(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      print('Login Error: $e');
      return null;
    }
  }

  // ── Logout ──
  Future<void> logout() async {
    await _auth.signOut();
  }

  // ── Current User ──
  User? get currentUser => _auth.currentUser;

  // ── Forget Password ── ✅ ADD THIS
  Future<bool> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      print('✅ Password reset email sent to: $email');
      return true;
    } catch (e) {
      print('❌ Password reset error: $e');
      return false;
    }
  }

  // ── Auth State Stream ──
  Stream<User?> get authStateChanges => _auth.authStateChanges();
}
