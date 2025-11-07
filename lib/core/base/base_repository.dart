import 'package:social_media_app/core/error/error_handler.dart';

abstract class BaseRepository {
  final ErrorHandler _errorHandler;

  BaseRepository(this._errorHandler);

  Future<T> guardedCall<T>(
    Future<T> Function() call, {
    String? context,
    Map<String, dynamic>? extras,
  }) async {
    return _errorHandler.guard(call, context: context, extras: extras);
  }

  Stream<T> guardedStream<T>(
    Stream<T> stream, {
    String? context,
    Map<String, dynamic>? extras,
  }) {
    return _errorHandler.guardStream(stream, context: context, extras: extras);
  }
}
