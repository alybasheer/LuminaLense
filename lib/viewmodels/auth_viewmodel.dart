import 'package:flutter/material.dart';
import 'package:LuminaLense/models/user_model.dart';
import 'package:LuminaLense/services/supabase_service.dart';

class AuthViewModel extends ChangeNotifier {
  final _supabaseService = SupabaseService();

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  /// Check if user is already logged in on app startup
  Future<void> checkAuthStatus() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = _supabaseService.getCurrentUser();
      if (user != null) {
        _currentUser = UserModel(
          id: user.id,
          email: user.email ?? '',
          name: user.userMetadata?['name'],
          createdAt: DateTime.now(),
        );
      }
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Sign Up with email and password
  Future<bool> signUp({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _supabaseService.signUp(email: email, password: password);
      final user = _supabaseService.getCurrentUser();
      if (user != null) {
        _currentUser = UserModel(
          id: user.id,
          email: user.email ?? '',
          name: user.userMetadata?['name'],
          createdAt: DateTime.now(),
        );
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign In with email and password
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _supabaseService.signIn(email: email, password: password);
      final user = _supabaseService.getCurrentUser();
      if (user != null) {
        _currentUser = UserModel(
          id: user.id,
          email: user.email ?? '',
          name: user.userMetadata?['name'],
          createdAt: DateTime.now(),
        );
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Sign Out
  Future<void> signOut() async {
    try {
      await _supabaseService.signOut();
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Reset Password (sends email link)
  Future<bool> resetPassword({required String email}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _supabaseService.resetPassword(email: email);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Change Password for the currently signed-in user
  Future<bool> changePassword({required String newPassword}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _supabaseService.changePassword(newPassword: newPassword);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = _friendlyError(e.toString());
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Convert raw Supabase error messages into user-friendly strings
  String _friendlyError(String raw) {
    if (raw.contains('same password')) return 'New password must differ from the current one.';
    if (raw.contains('weak')) return 'Password is too weak. Use at least 6 characters.';
    if (raw.contains('session')) return 'Session expired. Please sign in again.';
    return 'Something went wrong. Please try again.';
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}