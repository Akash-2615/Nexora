import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';
import '../core/constants.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService = AuthService();

  AuthStatus _status = AuthStatus.unknown;
  UserModel? _user;
  String? _errorMsg;
  bool _loading = false;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get errorMsg => _errorMsg;
  bool get loading => _loading;
  String? get uid => _authService.currentUid;

  AuthProvider() {
    _init();
  }

  void _init() {
    _authService.authStateChanges.listen((User? firebaseUser) async {
      if (firebaseUser == null) {
        _status = AuthStatus.unauthenticated;
        _user = null;
      } else {
        _status = AuthStatus.authenticated;
        _user = await _authService.fetchCurrentUser();
      }
      notifyListeners();
    });
  }

  void _setLoading(bool val) {
    _loading = val;
    notifyListeners();
  }

  void _setError(String? msg) {
    _errorMsg = msg;
    notifyListeners();
  }

  Future<bool> signUp({
    required String email,
    required String password,
    required String displayName,
    required String username,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      final available = await _authService.isUsernameAvailable(username);
      if (!available) {
        _setError('Username already taken. Try another.');
        return false;
      }
      await _authService.signUpWithEmail(
        email: email,
        password: password,
        displayName: displayName,
        username: username,
      );
      _user = await _authService.fetchCurrentUser();
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_mapAuthError(e.code));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      await _authService.signInWithEmail(email: email, password: password);
      _user = await _authService.fetchCurrentUser();
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_mapAuthError(e.code));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signInWithGoogle() async {
    _setLoading(true);
    _setError(null);
    try {
      final cred = await _authService.signInWithGoogle();
      if (cred == null) {
        _setLoading(false);
        return false;
      }
      _user = await _authService.fetchCurrentUser();
      _status = AuthStatus.authenticated;
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Google sign-in failed. Please try again.');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _user = null;
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  Future<bool> sendPasswordReset(String email) async {
    try {
      await _authService.sendPasswordReset(email);
      return true;
    } catch (_) {
      return false;
    }
  }

  void refreshUser() async {
    if (uid == null) return;
    _user = await _authService.fetchCurrentUser();
    notifyListeners();
  }

  String _mapAuthError(String code) {
    switch (code) {
      case 'user-not-found':      return 'No account found with this email.';
      case 'wrong-password':      return 'Incorrect password.';
      case 'email-already-in-use': return 'Email is already registered.';
      case 'weak-password':       return 'Password must be at least 6 characters.';
      case 'invalid-email':       return 'Please enter a valid email.';
      case 'too-many-requests':   return 'Too many attempts. Try again later.';
      case 'network-request-failed': return 'Network error. Check your connection.';
      default:                    return 'Authentication failed. Please try again.';
    }
  }
}
