import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthProvider extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  User? user;

  AuthProvider() {
    user = _auth.currentUser;
    _auth.authStateChanges().listen((u) {
      user = u;
      notifyListeners();
    });
  }

  /// Returns null on success, or an error message.
  Future<String?> signIn(String email, String pass) => _run(
      () async => _auth.signInWithEmailAndPassword(email: email, password: pass));

  Future<String?> signUp(String email, String pass) => _run(() async =>
      _auth.createUserWithEmailAndPassword(email: email, password: pass));

  Future<void> signOut() => _auth.signOut();

  Future<String?> _run(Future<void> Function() f) async {
    try {
      await f();
      return null;
    } on FirebaseAuthException catch (e) {
      return _message(e.code);
    } catch (_) {
      return 'Something went wrong';
    }
  }

  String _message(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Wrong email or password';
      case 'email-already-in-use':
        return 'This email is already registered';
      case 'weak-password':
        return 'Password must be at least 6 characters';
      case 'network-request-failed':
        return 'No internet connection';
      case 'too-many-requests':
        return 'Too many attempts, try again later';
      case 'operation-not-allowed':
        return 'Email/Password sign-in is not enabled in Firebase';
      default:
        return 'Authentication error ($code)';
    }
  }
}
