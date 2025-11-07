import 'package:social_media_app/core/services/crashlytics_service.dart';

abstract class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  AppException(this.message, {this.code, this.originalError, this.stackTrace});

  @override
  String toString() =>
      'AppException: $message${code != null ? ' ($code)' : ''}';
}

class NetworkException extends AppException {
  NetworkException(
    String message, {
    String? code,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
         message,
         code: code,
         originalError: originalError,
         stackTrace: stackTrace,
       );
}

class AuthException extends AppException {
  AuthException(
    String message, {
    String? code,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
         message,
         code: code,
         originalError: originalError,
         stackTrace: stackTrace,
       );
}

class DatabaseException extends AppException {
  DatabaseException(
    String message, {
    String? code,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
         message,
         code: code,
         originalError: originalError,
         stackTrace: stackTrace,
       );
}

class ValidationException extends AppException {
  final Map<String, String> errors;

  ValidationException(
    String message, {
    required this.errors,
    String? code,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
         message,
         code: code,
         originalError: originalError,
         stackTrace: stackTrace,
       );
}

class ErrorHandler {
  static final ErrorHandler _instance = ErrorHandler._internal();
  factory ErrorHandler() => _instance;
  ErrorHandler._internal();

  final CrashlyticsService _crashlytics = CrashlyticsService();

  Future<void> handleError(
    dynamic error,
    StackTrace? stackTrace, {
    String? context,
    Map<String, dynamic>? extras,
  }) async {
    // Log the error
    print('Error occurred: $error');
    if (stackTrace != null) print(stackTrace);

    // Record to crashlytics
    try {
      if (extras != null) {
        for (final entry in extras.entries) {
          await _crashlytics.setCustomKey(entry.key, entry.value.toString());
        }
      }

      if (context != null) {
        await _crashlytics.setCustomKey('error_context', context);
      }

      if (error is AppException) {
        await _crashlytics.recordError(
          error,
          error.stackTrace ?? stackTrace,
          reason: error.message,
          fatal: false,
        );
      } else {
        await _crashlytics.recordError(
          error,
          stackTrace,
          reason: context ?? 'Uncaught error',
          fatal: false,
        );
      }
    } catch (e) {
      print('Failed to record error to crashlytics: $e');
    }
  }

  Future<T> guard<T>(
    Future<T> Function() operation, {
    String? context,
    Map<String, dynamic>? extras,
  }) async {
    try {
      return await operation();
    } catch (e, stackTrace) {
      await handleError(e, stackTrace, context: context, extras: extras);
      rethrow;
    }
  }

  Stream<T> guardStream<T>(
    Stream<T> stream, {
    String? context,
    Map<String, dynamic>? extras,
  }) {
    return stream.handleError((error, stackTrace) async {
      await handleError(error, stackTrace, context: context, extras: extras);
      throw error;
    });
  }
}
