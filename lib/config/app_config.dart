class AppConfig {
  static const String appName = 'Social Media App';
  static const String appVersion = '1.0.0';

  // API Configuration
  static const String baseUrl = 'your-api-url';

  // Firebase Configuration
  static const bool useEmulator = false;

  // Theme Configuration
  static const bool isDarkModeEnabled = true;

  // Cache Configuration
  static const int cacheTimeout = 3600; // 1 hour in seconds

  // Image Configuration
  static const int maxImageSize = 1024 * 1024 * 5; // 5MB
  static const List<String> supportedImageTypes = ['jpg', 'jpeg', 'png'];

  // Video Configuration
  static const int maxVideoSize = 1024 * 1024 * 50; // 50MB
  static const int maxVideoDuration = 60; // seconds

  // Pagination
  static const int defaultPageSize = 10;
}
