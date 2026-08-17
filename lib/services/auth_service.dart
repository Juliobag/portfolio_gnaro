import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  FirebaseAuth? _auth;

  AuthService() {
    try {
      _auth = FirebaseAuth.instance;
    } catch (e) {
      print("Firebase Auth not initialized: $e");
    }
  }

  // Stream to listen to auth state changes
  Stream<User?> get user => _auth?.authStateChanges() ?? const Stream.empty();

  // Sign in with email and password
  Future<UserCredential?> signIn(String email, String password) async {
    if (_auth == null) {
      throw Exception("Firebase Auth n'est pas initialisé. Vérifiez votre configuration.");
    }
    try {
      return await _auth!.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      print("FirebaseAuthException code: ${e.code}");
      rethrow;
    } catch (e) {
      print("Error signing in: $e");
      rethrow;
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth?.signOut();
  }

  // Check if current user is admin
  bool get isAdmin => _auth?.currentUser != null;
}
