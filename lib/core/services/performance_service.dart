import 'package:firebase_performance/firebase_performance.dart';

class PerformanceService {
  static final PerformanceService _instance = PerformanceService._internal();
  factory PerformanceService() => _instance;
  PerformanceService._internal();

  final FirebasePerformance _performance = FirebasePerformance.instance;

  Future<void> startTrace(String name) async {
    final trace = _performance.newTrace(name);
    await trace.start();
  }

  Future<void> stopTrace(String name) async {
    final trace = _performance.newTrace(name);
    await trace.stop();
  }

  Future<Trace> beginTrace(String name) async {
    final trace = _performance.newTrace(name);
    await trace.start();
    return trace;
  }

  HttpMetric newHttpMetric(String url, HttpMethod method) {
    return _performance.newHttpMetric(url, method);
  }

  Future<void> recordNetworkRequest({
    required String url,
    required HttpMethod method,
    required int responseTime,
    required int responseSize,
    int statusCode = 200,
  }) async {
    final metric = _performance.newHttpMetric(url, method);

    await metric.start();

    metric.responsePayloadSize = responseSize;
    metric.httpResponseCode = statusCode;

    // Simulate the network request time
    await Future.delayed(Duration(milliseconds: responseTime));

    await metric.stop();
  }

  Future<T> measureOperation<T>({
    required String name,
    required Future<T> Function() operation,
    Map<String, String>? metrics,
  }) async {
    final trace = await beginTrace(name);

    if (metrics != null) {
      metrics.forEach((key, value) {
        trace.putAttribute(key, value);
      });
    }

    try {
      final result = await operation();
      return result;
    } finally {
      await trace.stop();
    }
  }

  Future<void> recordLoadTime(String screen, int loadTimeMs) async {
    final trace = await beginTrace('screen_load_$screen');
    trace.putAttribute('screen_name', screen);
    trace.putAttribute('load_time', loadTimeMs.toString());
    await trace.stop();
  }

  Future<void> recordFeedLoadMetrics({
    required int postCount,
    required int loadTimeMs,
    required bool isCache,
  }) async {
    final trace = await beginTrace('feed_load');
    trace.putAttribute('source', isCache ? 'cache' : 'network');
    trace.putAttribute('post_count', postCount.toString());
    trace.putAttribute('load_time', loadTimeMs.toString());
    await trace.stop();
  }
}
