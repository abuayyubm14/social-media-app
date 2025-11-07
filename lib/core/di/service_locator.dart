import 'package:social_media_app/core/services/analytics_service.dart';
import 'package:social_media_app/core/services/crashlytics_service.dart';
import 'package:social_media_app/core/services/notification_service.dart';
import 'package:social_media_app/core/services/performance_service.dart';
import 'package:social_media_app/core/error/error_handler.dart';
import 'package:social_media_app/features/auth/data/repositories/firebase_auth_repository.dart';
import 'package:social_media_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:social_media_app/features/feed/data/repositories/firebase_post_repository.dart';
import 'package:social_media_app/features/feed/domain/repositories/post_repository.dart';

class ServiceLocator {
  static final ServiceLocator _instance = ServiceLocator._internal();
  factory ServiceLocator() => _instance;
  ServiceLocator._internal();

  final Map<Type, dynamic> _instances = {};
  final Map<Type, dynamic Function()> _factories = {};

  void registerSingleton<T>(T instance) {
    _instances[T] = instance;
  }

  void registerFactory<T>(T Function() factory) {
    _factories[T] = factory;
  }

  T get<T>() {
    if (_instances.containsKey(T)) {
      return _instances[T] as T;
    }

    if (_factories.containsKey(T)) {
      final factory = _factories[T];
      if (factory == null) {
        throw Exception('No factory found for type $T');
      }
      return factory() as T;
    }

    throw Exception('No instance or factory found for type $T');
  }

  bool isRegistered<T>() {
    return _instances.containsKey(T) || _factories.containsKey(T);
  }

  void reset() {
    _instances.clear();
    _factories.clear();
  }
}

final serviceLocator = ServiceLocator();

void setupServiceLocator() {
  // Core services
  serviceLocator.registerSingleton<ErrorHandler>(ErrorHandler());
  serviceLocator.registerSingleton<AnalyticsService>(AnalyticsService());
  serviceLocator.registerSingleton<CrashlyticsService>(CrashlyticsService());
  serviceLocator.registerSingleton<NotificationService>(NotificationService());
  serviceLocator.registerSingleton<PerformanceService>(PerformanceService());

  // Repositories
  serviceLocator.registerSingleton<AuthRepository>(FirebaseAuthRepository());
  serviceLocator.registerSingleton<PostRepository>(FirebasePostRepository());
}
