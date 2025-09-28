class AppConstants {
  // App Info
  static const String appName = 'Meminto';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Memory Assistant - Face Recognition App';
  
  // API Configuration
  static const String apiBaseUrl = 'https://c5225c0c6e59.ngrok-free.app/api/v1';
  static const String apiTimeout = '30'; // seconds
  
  // Face Detection Settings
  static const double faceDetectionConfidenceThreshold = 0.6;
  static const double faceRecognitionThreshold = 0.85;
  
  // Image Processing
  static const int maxImageSize = 1024;
  static const int imageQuality = 85;
  
  // UI Constants
  static const double borderRadius = 12.0;
  static const double cardElevation = 4.0;
  static const double padding = 16.0;
  static const double margin = 8.0;
  
  // Animation Durations
  static const Duration shortAnimation = Duration(milliseconds: 200);
  static const Duration mediumAnimation = Duration(milliseconds: 400);
  static const Duration longAnimation = Duration(milliseconds: 600);
  
  // Storage Keys
  static const String contactsKey = 'stored_contacts';
  static const String settingsKey = 'app_settings';
  static const String cacheKey = 'image_cache';
}

