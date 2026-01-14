import 'package:flutter/material.dart';
import '../services/auth_repository.dart';
import '../models/user_model.dart';

/// Authentication provider for managing user session state
class AuthProvider extends ChangeNotifier {
  final AuthRepository _authRepository;
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider(this._authRepository);

  /// Current logged in user
  UserModel? get currentUser => _currentUser;

  /// Whether a login operation is in progress
  bool get isLoading => _isLoading;

  /// Last error message
  String? get errorMessage => _errorMessage;

  /// Check if user is logged in
  bool get isLoggedIn => _currentUser != null;

  /// Check if current user is admin
  bool get isAdmin => _currentUser?.isAdmin ?? false;

  /// Load existing session from storage
  Future<void> loadSession() async {
    _isLoading = true;
    notifyListeners();

    _currentUser = await _authRepository.loadSession();

    _isLoading = false;
    notifyListeners();
  }

  /// Attempt login with credentials
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.login(email, password);

      if (user != null) {
        _currentUser = user;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Invalid email or password';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Register a new user
  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _authRepository.signUp(
        name: name,
        email: email,
        password: password,
      );

      if (user != null) {
        _currentUser = user;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Registration failed';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout current user
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    await _authRepository.logout();
    _currentUser = null;

    _isLoading = false;
    notifyListeners();
  }

  /// Delete user account
  Future<void> deleteAccount() async {
    _isLoading = true;
    notifyListeners();

    await _authRepository.deleteAccount();
    _currentUser = null;

    _isLoading = false;
    notifyListeners();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
