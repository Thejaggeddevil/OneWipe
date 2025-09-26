import 'package:flutter/material.dart';

class AppConfig {
  static const String appName = 'Secure Data Wipe';
  static const String appVersion = '1.0.0';
  static const String appBuildNumber = '1';
  
  // API Configuration
  static const String defaultApiBaseUrl = 'http://localhost:4000';
  static const String productionApiBaseUrl = 'https://api.securedatawipe.com';
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration connectTimeout = Duration(seconds: 10);
  
  // App Configuration
  static const bool enableDebugMode = true;
  static const bool enableAnalytics = false;
  static const bool enableCrashReporting = false;
  
  // Storage Configuration
  static const String hiveBoxName = 'secure_data_wipe';
  static const String settingsBoxName = 'settings';
  static const String certificatesBoxName = 'certificates';
  static const String logsBoxName = 'wipe_logs';
  
  // Security Configuration
  static const int maxFailedAttempts = 3;
  static const Duration lockoutDuration = Duration(minutes: 15);
  static const int minPasswordLength = 8;
  
  // File Configuration
  static const List<String> allowedLogFileExtensions = ['.json'];
  static const int maxLogFileSize = 10 * 1024 * 1024; // 10MB
  static const int maxCertificateFileSize = 5 * 1024 * 1024; // 5MB
  
  // Blockchain Configuration
  static const String defaultChainNetwork = 'ethereum';
  static const String blockchainExplorerUrl = 'https://etherscan.io';
  
  // UI Configuration
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 600);
  static const Duration debounceDelay = Duration(milliseconds: 500);
  
  // Supported locales
  static const List<Locale> supportedLocales = [
    Locale('en', 'US'), // English (US)
    Locale('es', 'ES'), // Spanish (Spain)
    Locale('fr', 'FR'), // French (France)
    Locale('de', 'DE'), // German (Germany)
    Locale('zh', 'CN'), // Chinese (Simplified)
    Locale('ja', 'JP'), // Japanese
    Locale('ko', 'KR'), // Korean
    Locale('ru', 'RU'), // Russian
    Locale('ar', 'SA'), // Arabic (Saudi Arabia)
    Locale('hi', 'IN'), // Hindi (India)
  ];
  
  // Device detection settings
  static const Duration deviceScanTimeout = Duration(seconds: 15);
  static const int maxDeviceRetries = 3;
  
  // Wipe process settings
  static const Duration progressUpdateInterval = Duration(milliseconds: 100);
  static const int defaultWipeChunkSize = 8 * 1024 * 1024; // 8MB
  
  // Certificate settings
  static const Duration certificateExpirationWarning = Duration(days: 30);
  static const int maxCertificatesStorage = 1000;
  
  // Logging configuration
  static const int maxLogEntries = 10000;
  static const Duration logRetentionPeriod = Duration(days: 365);
  
  // App URLs
  static const String privacyPolicyUrl = 'https://securedatawipe.com/privacy';
  static const String termsOfServiceUrl = 'https://securedatawipe.com/terms';
  static const String supportUrl = 'https://securedatawipe.com/support';
  static const String documentationUrl = 'https://docs.securedatawipe.com';
  static const String githubUrl = 'https://github.com/sih/secure-data-wiping';
  
  // Feature flags
  static const bool enableBiometricAuth = true;
  static const bool enableOfflineMode = true;
  static const bool enableAdvancedSettings = true;
  static const bool enableExperimentalFeatures = false;
  static const bool enableTelemetry = false;
  
  // Compliance settings
  static const List<String> supportedStandards = [
    'NIST SP 800-88 Rev. 1',
    'DoD 5220.22-M',
    'BSI-GS',
    'CESG CPA',
  ];
  
  // Error tracking
  static const int maxErrorReports = 100;
  static const Duration errorReportRetention = Duration(days: 7);
  
  // Performance monitoring
  static const bool enablePerformanceMonitoring = true;
  static const Duration performanceMetricsInterval = Duration(minutes: 1);
  
  // Environment detection
  static bool get isDebug {
    bool inDebugMode = false;
    assert(inDebugMode = true);
    return inDebugMode;
  }
  
  static bool get isRelease => !isDebug;
  
  static String get currentApiBaseUrl {
    return isDebug ? defaultApiBaseUrl : productionApiBaseUrl;
  }
  
  // App info getters
  static String get fullVersion => '$appVersion+$appBuildNumber';
  
  static String get userAgent => '$appName/$fullVersion';
  
  // Validation helpers
  static bool isValidApiUrl(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.hasScheme && (uri.scheme == 'http' || uri.scheme == 'https');
    } catch (e) {
      return false;
    }
  }
  
  static bool isValidFileSize(int bytes, int maxSize) {
    return bytes > 0 && bytes <= maxSize;
  }
  
  static bool isValidFileExtension(String fileName, List<String> allowedExtensions) {
    return allowedExtensions.any((ext) => fileName.toLowerCase().endsWith(ext));
  }
  
  // Platform-specific configurations
  static const Map<String, dynamic> iosConfig = {
    'minimumVersion': '12.0',
    'teamId': 'YOUR_TEAM_ID',
    'bundleId': 'com.securedatawipe.app',
  };
  
  static const Map<String, dynamic> androidConfig = {
    'minimumSdkVersion': 21,
    'targetSdkVersion': 34,
    'applicationId': 'com.securedatawipe.app',
  };
}