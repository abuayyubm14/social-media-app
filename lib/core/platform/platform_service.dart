import 'dart:io';
import 'package:flutter/foundation.dart';

class PlatformService {
  static final PlatformService _instance = PlatformService._internal();
  factory PlatformService() => _instance;
  PlatformService._internal();

  bool get isWeb => kIsWeb;
  bool get isAndroid => !kIsWeb && Platform.isAndroid;
  bool get isIOS => !kIsWeb && Platform.isIOS;
  bool get isMacOS => !kIsWeb && Platform.isMacOS;
  bool get isWindows => !kIsWeb && Platform.isWindows;
  bool get isLinux => !kIsWeb && Platform.isLinux;
  bool get isDesktop => !kIsWeb && (isMacOS || isWindows || isLinux);
  bool get isMobile => !kIsWeb && (isAndroid || isIOS);

  String get operatingSystem {
    if (kIsWeb) return 'web';
    return Platform.operatingSystem;
  }

  String get operatingSystemVersion {
    if (kIsWeb) return 'web';
    return Platform.operatingSystemVersion;
  }

  int? get numberOfProcessors {
    if (kIsWeb) return null;
    return Platform.numberOfProcessors;
  }

  String? get localHostname {
    if (kIsWeb) return null;
    return Platform.localHostname;
  }

  Map<String, String> get environment {
    if (kIsWeb) return {};
    return Platform.environment;
  }

  Future<bool> canVibrate() async {
    if (!isMobile) return false;
    // Implement platform-specific vibration check
    return true;
  }

  Future<void> vibrate() async {
    if (!await canVibrate()) return;
    // Implement platform-specific vibration
  }

  Future<bool> canRequestNotificationPermission() async {
    if (isWeb) return false;
    if (isMobile) return true;
    return false;
  }

  Future<bool> hasNotificationPermission() async {
    if (!await canRequestNotificationPermission()) return false;
    // Implement platform-specific permission check
    return false;
  }

  Future<bool> requestNotificationPermission() async {
    if (!await canRequestNotificationPermission()) return false;
    // Implement platform-specific permission request
    return false;
  }

  Future<bool> canAccessCamera() async {
    if (isWeb) return false;
    // Implement platform-specific camera permission check
    return true;
  }

  Future<bool> canAccessGallery() async {
    if (isWeb) return false;
    // Implement platform-specific gallery permission check
    return true;
  }

  Future<bool> canAccessLocation() async {
    if (isWeb) return false;
    // Implement platform-specific location permission check
    return true;
  }

  String get defaultImagePickerSource {
    if (isWeb || isDesktop) return 'gallery';
    return 'camera';
  }

  String get defaultShareMethod {
    if (isWeb) return 'web';
    if (isDesktop) return 'clipboard';
    return 'native';
  }
}
