import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'user_model.dart';
import 'auth_service.dart';

enum AuthStatus {
  uninitialized,
  authenticated,
  unauthenticated,
  authenticating,
}

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus _status = AuthStatus.uninitialized;
  UserModel? _user;
  String? _errorMessage;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading => _status == AuthStatus.authenticating;

  AuthProvider() {
    _initializeAuth();
  }

  void _initializeAuth() {
    _authService.authStateChanges.listen((User? firebaseUser) async {
      if (firebaseUser == null) {
        _status = AuthStatus.unauthenticated;
        _user = null;
      } else {
        _status = AuthStatus.authenticated;
        _user = await _authService.getCurrentUserData();
      }
      notifyListeners();
    });
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    try {
      _setAuthenticating();
      _clearError();

      final user = await _authService.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (user != null) {
        _user = user;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      } else {
        _setError('فشل في تسجيل الدخول');
        return false;
      }
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String password,
    required String username,
    required String phoneNumber,
    required String city,
  }) async {
    try {
      _setAuthenticating();
      _clearError();

      final user = await _authService.registerWithEmailAndPassword(
        email: email,
        password: password,
        username: username,
        phoneNumber: phoneNumber,
        city: city,
      );

      if (user != null) {
        _user = user;
        _status = AuthStatus.authenticated;
        notifyListeners();
        return true;
      } else {
        _setError('فشل في إنشاء الحساب');
        return false;
      }
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
      _user = null;
      _status = AuthStatus.unauthenticated;
      _clearError();
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    }
  }

  Future<bool> resetPassword({required String email}) async {
    try {
      _clearError();
      await _authService.resetPassword(email: email);
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> updateProfile({
    String? username,
    String? phoneNumber,
    String? city,
    String? profileImageUrl,
  }) async {
    try {
      if (_user == null) return false;

      _clearError();
      final updatedUser = await _authService.updateUserProfile(
        uid: _user!.uid,
        username: username,
        phoneNumber: phoneNumber,
        city: city,
        profileImageUrl: profileImageUrl,
      );

      if (updatedUser != null) {
        _user = updatedUser;
        notifyListeners();
        return true;
      }
      return false;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<void> refreshUserData() async {
    try {
      if (_user != null) {
        final updatedUser = await _authService.getCurrentUserData();
        if (updatedUser != null) {
          _user = updatedUser;
          notifyListeners();
        }
      }
    } catch (e) {
      debugPrint('Error refreshing user data: $e');
    }
  }

  Future<bool> updateUserRating({
    required String uid,
    required double newRating,
    required bool isSeller,
  }) async {
    try {
      await _authService.updateUserRating(
        uid: uid,
        newRating: newRating,
        isSeller: isSeller,
      );

      // Refresh user data to get updated ratings
      await refreshUserData();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> incrementSuccessfulSales() async {
    try {
      if (_user == null) return false;

      await _authService.incrementSuccessfulSales(uid: _user!.uid);

      // Refresh user data to get updated count and possibly upgraded level
      await refreshUserData();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> sendEmailVerification() async {
    try {
      await _authService.sendEmailVerification();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  Future<bool> deleteAccount() async {
    try {
      await _authService.deleteAccount();
      _user = null;
      _status = AuthStatus.unauthenticated;
      _clearError();
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    }
  }

  void _setAuthenticating() {
    _status = AuthStatus.authenticating;
    notifyListeners();
  }

  void _setError(String error) {
    _errorMessage = error;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }

  // Helper methods for UI
  bool get isEmailVerified => _authService.isEmailVerified;

  String get displayName => _user?.username ?? 'مستخدم';

  String get accountLevelDisplayName {
    switch (_user?.accountLevel) {
      case 'مميز':
        return 'بائع مميز';
      case 'ذهبي':
        return 'بائع ذهبي';
      default:
        return 'مستخدم عادي';
    }
  }
}
