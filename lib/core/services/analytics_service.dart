import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  FirebaseAnalyticsObserver getAnalyticsObserver() {
    return FirebaseAnalyticsObserver(analytics: _analytics);
  }

  Future<void> logEvent({
    required String name,
    Map<String, Object?>? parameters,
  }) async {
    await _analytics.logEvent(name: name, parameters: parameters);
  }

  Future<void> setCurrentScreen(String screenName) async {
    await _analytics.setCurrentScreen(screenName: screenName);
  }

  Future<void> setUserId(String userId) async {
    await _analytics.setUserId(id: userId);
  }

  Future<void> logLogin(String method) async {
    await _analytics.logLogin(loginMethod: method);
  }

  Future<void> logSignUp(String method) async {
    await _analytics.logSignUp(signUpMethod: method);
  }

  Future<void> logPostCreated() async {
    await _analytics.logEvent(name: 'post_created');
  }

  Future<void> logPostLiked() async {
    await _analytics.logEvent(name: 'post_liked');
  }

  Future<void> logPostShared() async {
    await _analytics.logEvent(name: 'post_shared');
  }

  Future<void> logProfileView(String viewedUserId) async {
    await _analytics.logEvent(
      name: 'profile_view',
      parameters: {'viewed_user_id': viewedUserId},
    );
  }

  Future<void> logFollow(String followedUserId) async {
    await _analytics.logEvent(
      name: 'follow_user',
      parameters: {'followed_user_id': followedUserId},
    );
  }

  Future<void> logSearch(String searchTerm) async {
    await _analytics.logSearch(searchTerm: searchTerm);
  }
}
