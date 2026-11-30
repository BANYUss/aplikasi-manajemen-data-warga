import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

enum AuthStatus {
  initializing,
  authenticated,
  unauthenticated,
}

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthService authService,
    required ApiClient apiClient,
    required SharedPreferences prefs,
  })  : _authService = authService,
        _apiClient = apiClient,
        _prefs = prefs {
    _apiClient.setUnauthorizedHandler(handleSessionExpired);
  }

  final AuthService _authService;
  final ApiClient _apiClient;
  final SharedPreferences _prefs;

  AuthStatus _status = AuthStatus.initializing;
  UserModel? _user;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _sessionNotice;

  AuthStatus get status => _status;
  UserModel? get user => _user;
  bool get isAuthenticated => _status == AuthStatus.authenticated && _user != null;
  bool get isSubmitting => _isSubmitting;
  bool get isAdmin => _user?.isAdmin ?? false;
  String? get errorMessage => _errorMessage;
  String? get sessionNotice => _sessionNotice;
  String get serverUrl => _apiClient.currentBaseUrl;

  Future<void> initialize() async {
    _status = AuthStatus.initializing;
    notifyListeners();

    final token = _prefs.getString(AppConstants.tokenKey);
    final rawUser = _prefs.getString(AppConstants.userKey);

    if (token == null || token.isEmpty) {
      _user = null;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return;
    }

    UserModel? cachedUser;
    if (rawUser != null && rawUser.isNotEmpty) {
      try {
        final decoded = jsonDecode(rawUser);
        if (decoded is Map<String, dynamic>) {
          cachedUser = UserModel.fromJson(decoded);
        }
      } catch (_) {
        cachedUser = null;
      }
    }

    try {
      final freshUser = await _authService.fetchMe();
      _user = freshUser;
      await _prefs.setString(
        AppConstants.userKey,
        jsonEncode(freshUser.toJson()),
      );
      _status = AuthStatus.authenticated;
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        await _clearLocalSession();
        _user = null;
        _status = AuthStatus.unauthenticated;
      } else if (cachedUser != null) {
        _user = cachedUser;
        _status = AuthStatus.authenticated;
      } else {
        await _clearLocalSession();
        _user = null;
        _status = AuthStatus.unauthenticated;
      }
    } catch (_) {
      if (cachedUser != null) {
        _user = cachedUser;
        _status = AuthStatus.authenticated;
      } else {
        await _clearLocalSession();
        _user = null;
        _status = AuthStatus.unauthenticated;
      }
    }

    notifyListeners();
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    _isSubmitting = true;
    _errorMessage = null;
    _sessionNotice = null;
    notifyListeners();

    try {
      final result = await _authService.login(email: email, password: password);
      await _prefs.setString(AppConstants.tokenKey, result.token);
      await _prefs.setString(
        AppConstants.userKey,
        jsonEncode(result.user.toJson()),
      );
      _user = result.user;
      _status = AuthStatus.authenticated;
      _isSubmitting = false;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _isSubmitting = false;
      notifyListeners();
      return false;
    } catch (_) {
      _errorMessage = 'Terjadi kesalahan tidak terduga saat login.';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _isSubmitting = true;
    notifyListeners();

    try {
      await _authService.logout();
    } catch (_) {
      // Tetap lanjut hapus sesi lokal meski server sedang tidak terjangkau.
    } finally {
      await _clearLocalSession();
      _user = null;
      _errorMessage = null;
      _sessionNotice = null;
      _status = AuthStatus.unauthenticated;
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void handleSessionExpired() {
    if (_status == AuthStatus.unauthenticated && _user == null) return;
    _user = null;
    _errorMessage = null;
    _sessionNotice = 'Sesi Anda telah berakhir. Silakan masuk kembali.';
    _status = AuthStatus.unauthenticated;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null && _sessionNotice == null) return;
    _errorMessage = null;
    _sessionNotice = null;
    notifyListeners();
  }

  Future<void> updateServerUrl(String url) async {
    await _apiClient.updateBaseUrl(url);
    notifyListeners();
  }

  Future<void> resetServerUrl() async {
    await _apiClient.resetBaseUrl();
    notifyListeners();
  }

  Future<void> _clearLocalSession() async {
    await _prefs.remove(AppConstants.tokenKey);
    await _prefs.remove(AppConstants.userKey);
  }
}
