import 'package:firebase_auth/firebase_auth.dart';

/// User-friendly authentication failure surfaced by [AuthService].
class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Service encapsulating all Firebase Authentication operations.
class AuthService {
  AuthService({FirebaseAuth? firebaseAuth})
      : _auth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  /// Stream that emits whenever the signed-in user changes.
  /// Used by the root auth gate for session persistence across app restarts.
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Returns the currently authenticated user, or `null` if signed out.
  User? getCurrentUser() => _auth.currentUser;

  /// Registers a new user account with email and password.
  Future<User> registerUser({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Account could not be created. Please try again.');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e));
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw const AuthFailure(
        'An unexpected error occurred during registration. Please try again.',
      );
    }
  }

  /// Signs in an existing user with email and password.
  Future<User> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = credential.user;
      if (user == null) {
        throw const AuthFailure('Login failed. Please try again.');
      }
      return user;
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e));
    } on AuthFailure {
      rethrow;
    } catch (_) {
      throw const AuthFailure(
        'An unexpected error occurred during login. Please try again.',
      );
    }
  }

  /// Signs out the current user.
  Future<void> logoutUser() async {
    try {
      await _auth.signOut();
    } on FirebaseAuthException catch (e) {
      throw AuthFailure(_mapFirebaseAuthError(e));
    } catch (_) {
      throw const AuthFailure('Could not log out. Please try again.');
    }
  }

  String _mapFirebaseAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'The email address is not valid.';
      case 'user-disabled':
        return 'This account has been disabled. Please contact support.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password. Please check your credentials.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Use at least 6 characters.';
      case 'operation-not-allowed':
        return 'Email/password sign-in is not enabled in Firebase Console.';
      case 'too-many-requests':
        return 'Too many attempts. Please wait a moment and try again.';
      case 'network-request-failed':
        return 'Network error. Please check your internet connection.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }
}
