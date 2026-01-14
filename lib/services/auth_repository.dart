import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../helpers/consts.dart';
import '../models/user_model.dart';
import 'firebase_service.dart';
import 'prefs_service.dart';

/// Authentication repository using Firebase Auth
class AuthRepository {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final PrefsService _prefsService;

  AuthRepository(this._prefsService);

  /// Get current Firebase user
  User? get currentFirebaseUser => _auth.currentUser;

  /// Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Login with email and password
  Future<UserModel?> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user != null) {
        // Get user data from Firestore
        final userDoc = await FirebaseService.userDoc(
          credential.user!.uid,
        ).get();

        UserModel user;

        if (userDoc.exists) {
          // User exists in Firestore
          final userData = userDoc.data()!;
          user = UserModel(
            id: credential.user!.uid,
            name: userData['name'] ?? credential.user!.displayName ?? '',
            email: userData['email'] ?? email,
            role: userData['role'] ?? UserRole.user,
            createdAt:
                (userData['createdAt'] as Timestamp?)?.toDate() ??
                DateTime.now(),
          );
        } else {
          // User exists in Firebase Auth but not in Firestore - create the document
          final role = AdminEmails.isAdmin(email)
              ? UserRole.admin
              : UserRole.user;
          user = UserModel(
            id: credential.user!.uid,
            name: credential.user!.displayName ?? email.split('@')[0],
            email: email.trim(),
            role: role,
            createdAt: DateTime.now(),
          );

          // Create user document in Firestore
          await FirebaseService.userDoc(credential.user!.uid).set({
            'name': user.name,
            'email': user.email,
            'role': user.role,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }

        // Save to local prefs for offline access
        await _prefsService.saveUser(user);
        await _prefsService.setLoggedIn(true);

        return user;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      // Handle any other errors
      throw e.toString();
    }
  }

  /// Register a new user
  Future<UserModel?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      if (credential.user != null) {
        // Determine role based on admin email list
        final role = AdminEmails.isAdmin(email)
            ? UserRole.admin
            : UserRole.user;

        final user = UserModel(
          id: credential.user!.uid,
          name: name.trim(),
          email: email.trim(),
          role: role,
          createdAt: DateTime.now(),
        );

        // Save user to Firestore
        await FirebaseService.userDoc(credential.user!.uid).set({
          'name': user.name,
          'email': user.email,
          'role': user.role,
          'createdAt': FieldValue.serverTimestamp(),
        });

        // Save to local prefs
        await _prefsService.saveUser(user);
        await _prefsService.setLoggedIn(true);

        return user;
      }
      return null;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    } catch (e) {
      // Handle any other errors including generic exceptions
      throw e.toString();
    }
  }

  /// Load current session from Firebase and local storage
  Future<UserModel?> loadSession() async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) {
      await _prefsService.setLoggedIn(false);
      return null;
    }

    // Try to get from Firestore first
    try {
      final userDoc = await FirebaseService.userDoc(firebaseUser.uid).get();
      if (userDoc.exists) {
        final userData = userDoc.data()!;
        final user = UserModel(
          id: firebaseUser.uid,
          name: userData['name'] ?? '',
          email: userData['email'] ?? firebaseUser.email ?? '',
          role: userData['role'] ?? UserRole.user,
          createdAt:
              (userData['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
        );

        await _prefsService.saveUser(user);
        await _prefsService.setLoggedIn(true);
        return user;
      }
    } catch (e) {
      // Fall back to local storage
    }

    // Fall back to local prefs
    return _prefsService.loadUser();
  }

  /// Logout
  Future<void> logout() async {
    await _auth.signOut();
    await _prefsService.setLoggedIn(false);
  }

  /// Delete account
  Future<bool> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        // Delete user data from Firestore
        await FirebaseService.userDoc(user.uid).delete();
        // Delete Firebase Auth user
        await user.delete();
      }
      await _prefsService.setLoggedIn(false);
      await _prefsService.clearUser();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Handle Firebase Auth exceptions
  String _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'weak-password':
        return 'Password is too weak (min 6 characters).';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'operation-not-allowed':
        return 'Email/password sign in is not enabled.';
      default:
        return e.message ?? 'Authentication failed: ${e.code}';
    }
  }
}
