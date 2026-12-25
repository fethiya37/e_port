import 'dart:convert';

import 'package:flutter/services.dart';

import 'app_locale.dart';

abstract final class ApiError {
  static final Map<String, Map<String, dynamic>> _cache = {};

  static Future<Map<String, dynamic>> _translations(String language) async {
    if (_cache.containsKey(language)) {
      return _cache[language]!;
    }

    try {
      final raw = await rootBundle.loadString(
        'assets/translations/errors_$language.json',
      );

      final values = Map<String, dynamic>.from(jsonDecode(raw) as Map);

      _cache[language] = values;

      return values;
    } catch (_) {
      return {};
    }
  }

  static Map<String, dynamic> decodeResponse(String body) {
    try {
      final decoded = jsonDecode(body);

      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}

    return {};
  }

  static String? codeFromResponse(String body) {
    final code = decodeResponse(body)['code']?.toString().trim();

    return code == null || code.isEmpty ? null : code;
  }

  static String networkError() {
    return AppLocale.translate(
      en: 'Connection failed. Please try again.',
      am: 'ከሰርቨሩ ጋር መገናኘት አልተቻለም። እባክዎ እንደገና ይሞክሩ።',
    );
  }

  static String unexpectedError() {
    return AppLocale.translate(
      en: 'An unexpected error occurred.',
      am: 'ያልተጠበቀ ችግር ተከስቷል።',
    );
  }

  static String _fallbackCode(int statusCode) {
    return switch (statusCode) {
      400 => 'BAD_REQUEST',
      401 => 'UNAUTHORIZED',
      403 => 'FORBIDDEN',
      404 => 'NOT_FOUND',
      409 => 'CONFLICT',
      422 => 'VALIDATION_FAILED',
      429 => 'TOO_MANY_REQUESTS',
      500 => 'INTERNAL_SERVER_ERROR',
      502 || 503 || 504 => 'SERVICE_UNAVAILABLE',
      _ => 'REQUEST_FAILED',
    };
  }

  static String _interpolate(String message, dynamic params) {
    if (params is Map) {
      for (final entry in params.entries) {
        message = message.replaceAll(
          '{${entry.key}}',
          entry.value?.toString() ?? '',
        );
      }
    }

    return message;
  }

  static Future<String> fromResponse(int statusCode, String body) async {
    final language = AppLocale.languageCode;
    final translations = await _translations(language);
    final decoded = decodeResponse(body);

    final code = decoded['code']?.toString();
    final params = decoded['params'];
    final translated = translations[code];

    if (translated is String && translated.trim().isNotEmpty) {
      return _interpolate(translated, params);
    }

    final message = decoded['message'];

    if (language == 'en') {
      if (message is List && message.isNotEmpty) {
        return message.join('\n');
      }

      if (message is String && message.trim().isNotEmpty) {
        return message;
      }
    }

    final fallback = translations[_fallbackCode(statusCode)];

    if (fallback is String && fallback.trim().isNotEmpty) {
      return _interpolate(fallback, params);
    }

    return language == 'am'
        ? 'ጥያቄውን ማጠናቀቅ አልተቻለም። (HTTP $statusCode)'
        : 'The request could not be completed. (HTTP $statusCode)';
  }
}
