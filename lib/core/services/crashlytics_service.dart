import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';

class CrashlyticsService {
  static final CrashlyticsService _instance = CrashlyticsService._internal();
  factory CrashlyticsService() => _instance;
  CrashlyticsService._internal();

  final FirebaseCrashlytics _crashlytics = FirebaseCrashlytics.instance;

  Future<void> init() async {
    // Pass all uncaught errors to Crashlytics
    FlutterError.onError = _crashlytics.recordFlutterError;

    // Pass all uncaught asynchronous errors that aren't handled by the Flutter framework to Crashlytics
    PlatformDispatcher.instance.onError = (error, stack) {
      _crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
  }

  Future<void> setUserIdentifier(String userId) async {
    await _crashlytics.setUserIdentifier(userId);
  }

  Future<void> log(String message) async {
    await _crashlytics.log(message);
  }

  Future<void> recordError(
    dynamic exception,
    StackTrace? stack, {
    dynamic reason,
    Iterable<Object> information = const [],
    bool fatal = false,
  }) async {
    await _crashlytics.recordError(
      exception,
      stack,
      reason: reason,
      information: information,
      fatal: fatal,
    );
  }

  Future<void> setCustomKey(String key, dynamic value) async {
    await _crashlytics.setCustomKey(key, value);
  }

  Future<void> recordOperationError({
    required String operation,
    required dynamic error,
    StackTrace? stackTrace,
    Map<String, dynamic>? parameters,
  }) async {
    if (parameters != null) {
      for (final entry in parameters.entries) {
        await setCustomKey(entry.key, entry.value);
      }
    }

    await setCustomKey('operation', operation);
    await recordError(
      error,
      stackTrace,
      reason: 'Error during $operation',
      fatal: false,
    );
  }

  Future<void> recordNetworkError({
    required String url,
    required String method,
    required dynamic error,
    int? statusCode,
    String? response,
  }) async {
    await setCustomKey('url', url);
    await setCustomKey('method', method);
    if (statusCode != null) {
      await setCustomKey('status_code', statusCode);
    }
    if (response != null) {
      await setCustomKey('response', response);
    }

    await recordError(
      error,
      null,
      reason: 'Network error: $method $url',
      fatal: false,
    );
  }

  Future<void> recordHandledException(
    String context,
    dynamic exception,
    StackTrace? stack,
  ) async {
    await setCustomKey('handled_exception_context', context);
    await recordError(
      exception,
      stack,
      reason: 'Handled exception in $context',
      fatal: false,
    );
  }
}
