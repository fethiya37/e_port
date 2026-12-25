import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../../core/api_error.dart';
import '../../../core/app_locale.dart';
import '../../../core/config.dart';
import '../../../core/routes.dart';
import '../models/auth_user.dart';

class LoginResult {
  const LoginResult({required this.success, this.user, this.token, this.error});

  final bool success;
  final AuthUser? user;
  final String? token;
  final String? error;
}

class ChangePasswordResult {
  const ChangePasswordResult({required this.success, this.error});

  final bool success;
  final String? error;
}

const _kTokenKey = 'auth_token';
const _kUserKey = 'auth_user_json';

const _storage = FlutterSecureStorage();

const _allowedUserTypes = {'Driver', 'Controller', 'Admin', 'Superadmin'};

const _requestTimeout = Duration(seconds: 30);

AuthUser? currentUser;
String? authToken;

Timer? _expiryTimer;
bool _clearingSession = false;

Map<String, String> _headers({bool withAuth = false}) {
  return {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Accept-Language': AppLocale.languageCode,
    if (withAuth && authToken != null) 'Authorization': 'Bearer $authToken',
  };
}

int? _tokenExpiry(String token) {
  try {
    final parts = token.split('.');

    if (parts.length != 3) return null;

    final payload = utf8.decode(
      base64Url.decode(base64Url.normalize(parts[1])),
    );

    final data = jsonDecode(payload);

    return (data['exp'] as num?)?.toInt();
  } catch (_) {
    return null;
  }
}

Future<void> _clearLocalSession() async {
  _expiryTimer?.cancel();
  _expiryTimer = null;

  authToken = null;
  currentUser = null;

  await _storage.delete(key: _kTokenKey);
  await _storage.delete(key: _kUserKey);
}

Future<void> _handleUnauthorized() async {
  if (_clearingSession || authToken == null) return;

  _clearingSession = true;

  try {
    await _clearLocalSession();

    navigatorKey.currentState?.pushNamedAndRemoveUntil('/login', (_) => false);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = navigatorKey.currentContext;

      if (context == null) return;

      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(
          content: Text(
            AppLocale.translate(
              en: 'Session expired. Please log in again.',
              am: 'የመግቢያ ጊዜዎ አልፏል። እባክዎ እንደገና ይግቡ።',
            ),
          ),
        ),
      );
    });
  } finally {
    _clearingSession = false;
  }
}

void _startTokenExpiryWatcher(int expiry) {
  _expiryTimer?.cancel();

  final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

  final remaining = expiry - now;

  _expiryTimer = Timer(
    Duration(seconds: remaining > 0 ? remaining : 0),
    _handleUnauthorized,
  );
}

Future<void> restoreSession() async {
  try {
    final token = await _storage.read(key: _kTokenKey);
    final savedUser = await _storage.read(key: _kUserKey);

    if (token == null || savedUser == null) return;

    final user = AuthUser.fromJson(
      Map<String, dynamic>.from(jsonDecode(savedUser) as Map),
    );

    final expiry = _tokenExpiry(token);

    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    if (!_allowedUserTypes.contains(user.userType) ||
        (expiry != null && expiry <= now)) {
      await _clearLocalSession();
      return;
    }

    authToken = token;
    currentUser = user;

    if (expiry != null) {
      _startTokenExpiryWatcher(expiry);
    }
  } catch (_) {
    await _clearLocalSession();
  }
}

Future<LoginResult> login(String phone, String password) async {
  try {
    final response = await http
        .post(
          Uri.parse('${AppConfig.baseUrl}/auth/login'),
          headers: _headers(),
          body: jsonEncode({
            'phone_number': phone,
            'password': password,
            'as': 'Driver',
          }),
        )
        .timeout(_requestTimeout);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      return LoginResult(
        success: false,
        error: await ApiError.fromResponse(response.statusCode, response.body),
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    final token = data['access_token'] as String;

    final user = AuthUser.fromJson(
      Map<String, dynamic>.from(data['user'] as Map),
    );

    if (!_allowedUserTypes.contains(user.userType)) {
      return LoginResult(
        success: false,
        error: AppLocale.translate(
          en: 'Your account type is not permitted on this app.',
          am: 'የመለያዎ አይነት በዚህ መተግበሪያ አይፈቀድም።',
        ),
      );
    }

    await _storage.write(key: _kTokenKey, value: token);

    await _storage.write(key: _kUserKey, value: jsonEncode(user.toJson()));

    authToken = token;
    currentUser = user;

    final expiry = _tokenExpiry(token) ?? (data['exp'] as num?)?.toInt();

    if (expiry != null) {
      _startTokenExpiryWatcher(expiry);
    }

    return LoginResult(success: true, user: user, token: token);
  } on FormatException {
    return LoginResult(success: false, error: ApiError.unexpectedError());
  } catch (_) {
    return LoginResult(success: false, error: ApiError.networkError());
  }
}

Future<void> logout() async {
  try {
    if (authToken != null) {
      await http
          .post(
            Uri.parse('${AppConfig.baseUrl}/auth/logout'),
            headers: _headers(withAuth: true),
          )
          .timeout(_requestTimeout);
    }
  } catch (_) {
    // Local session must still be cleared.
  } finally {
    await _clearLocalSession();
  }
}

Future<http.Response> authGet(
  String path, {
  Duration timeout = _requestTimeout,
}) async {
  final requestToken = authToken;

  final response = await http
      .get(
        Uri.parse('${AppConfig.baseUrl}$path'),
        headers: _headers(withAuth: true),
      )
      .timeout(timeout);

  if (response.statusCode == 401 && requestToken == authToken) {
    await _handleUnauthorized();
  }

  return response;
}

Future<http.Response> authPost(
  String path,
  Map<String, dynamic> body, {
  Duration timeout = _requestTimeout,
}) async {
  final requestToken = authToken;

  final response = await http
      .post(
        Uri.parse('${AppConfig.baseUrl}$path'),
        headers: _headers(withAuth: true),
        body: jsonEncode(body),
      )
      .timeout(timeout);

  if (response.statusCode == 401 && requestToken == authToken) {
    await _handleUnauthorized();
  }

  return response;
}

Future<ChangePasswordResult> changePassword(
  String oldPassword,
  String newPassword,
) async {
  try {
    final response = await http
        .patch(
          Uri.parse('${AppConfig.baseUrl}/users/me/password'),
          headers: _headers(withAuth: true),
          body: jsonEncode({
            'old_password': oldPassword,
            'new_password': newPassword,
          }),
        )
        .timeout(_requestTimeout);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return const ChangePasswordResult(success: true);
    }

    return ChangePasswordResult(
      success: false,
      error: await ApiError.fromResponse(response.statusCode, response.body),
    );
  } catch (_) {
    return ChangePasswordResult(success: false, error: ApiError.networkError());
  }
}
