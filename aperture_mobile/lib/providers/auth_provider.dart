import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../repositories/auth_repository.dart';
import '../repositories/user_repository.dart';
import '../services/api_client.dart';
import '../services/watch_connectivity_service.dart';
import '../utils/media_url.dart';

enum AuthStatus { unknown, authenticated, unauthenticated, loading }

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._authRepository, this._userRepository);

  final AuthRepository _authRepository;
  final UserRepository _userRepository;
  final WatchConnectivityService _watchConnectivityService =
      WatchConnectivityService();

  AuthStatus _status = AuthStatus.unknown;
  String? _token;
  UserModel? _currentUser;
  String? _error;
  bool _busy = false;

  AuthStatus get status => _status;
  bool get isAuthenticated => _status == AuthStatus.authenticated;
  String? get token => _token;
  UserModel? get currentUser => _currentUser;
  String? get error => _error;
  bool get isBusy => _busy;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('auth_token');
    final userRaw = prefs.getString('auth_user');

    if (_token == null || _token!.isEmpty) {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      _syncWatchProfile();
      return;
    }

    if (userRaw != null && userRaw.isNotEmpty) {
      final json = jsonDecode(userRaw);
      if (json is Map<String, dynamic>) {
        _currentUser = UserModel.fromJson(json);
      }
    }

    _status = AuthStatus.authenticated;
    notifyListeners();
    _syncWatchProfile();

    await refreshMe(silent: true);
  }

  Future<void> login({required String login, required String password}) async {
    _setBusy(true);
    _error = null;

    try {
      final response = await _authRepository.login(
        login: login,
        password: password,
      );
      _token = response.token;
      _currentUser = response.user;
      _status = AuthStatus.authenticated;
      await _persistSession();
    } on ApiException catch (e) {
      _error = e.message;
      _status = AuthStatus.unauthenticated;
    } finally {
      _setBusy(false);
    }
  }

  Future<void> register({
    required String login,
    required String password,
    required String name,
    required String username,
    required String birthdate,
  }) async {
    _setBusy(true);
    _error = null;

    try {
      await _authRepository.register(
        login: login,
        password: password,
        name: name,
        username: username,
        birthdate: birthdate,
      );
      await this.login(login: username, password: password);
    } on ApiException catch (e) {
      _error = e.message;
      _status = AuthStatus.unauthenticated;
      _setBusy(false);
    }
  }

  Future<void> refreshMe({bool silent = false}) async {
    if (_token == null || _token!.isEmpty) {
      return;
    }

    if (!silent) {
      _setBusy(true);
    }

    try {
      _currentUser = await _userRepository.getCurrentUser();
      await _persistSession();
      _status = AuthStatus.authenticated;
    } on ApiException {
      await logout();
    } finally {
      if (!silent) {
        _setBusy(false);
      }
    }
  }

  Future<void> logout() async {
    _token = null;
    _currentUser = null;
    _status = AuthStatus.unauthenticated;
    _error = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('auth_user');
    notifyListeners();
    _syncWatchProfile();
  }

  Future<void> _persistSession() async {
    final prefs = await SharedPreferences.getInstance();
    if (_token != null) {
      await prefs.setString('auth_token', _token!);
    }
    if (_currentUser != null) {
      await prefs.setString('auth_user', jsonEncode(_currentUser!.toJson()));
    }
    notifyListeners();
    _syncWatchProfile();
  }

  void _syncWatchProfile() {
    unawaited(_sendWatchProfile());
  }

  Future<void> _sendWatchProfile() async {
    try {
      final user = _currentUser;
      if (user == null) {
        await _watchConnectivityService.clearProfile();
        return;
      }

      final profile = await _userRepository.getUserProfile(user.username);
      await _watchConnectivityService.updateProfile(
        fullName: profile.name,
        username: profile.username,
        avatarUrl: mediaUrl(profile.avatar),
        followers: profile.followersCount,
        posts: profile.postsCount,
        profileUrl:
            'https://aperture-taupe.vercel.app/${Uri.encodeComponent(profile.username)}',
      );
    } on ApiException catch (error) {
      debugPrint('Apple Watch profile lookup failed: ${error.message}');
    } on PlatformException catch (error) {
      debugPrint(
        'Apple Watch profile sync failed: ${error.message ?? error.code}',
      );
    } on MissingPluginException catch (error) {
      debugPrint('Apple Watch profile sync is unavailable: ${error.message}');
    }
  }

  void _setBusy(bool value) {
    _busy = value;
    if (value) {
      _status = AuthStatus.loading;
    } else if (_token != null && _token!.isNotEmpty) {
      _status = AuthStatus.authenticated;
    }
    notifyListeners();
  }
}
