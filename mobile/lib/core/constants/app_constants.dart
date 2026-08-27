class AppConstants {
  static const String appName = 'FocusFlow';
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000/api/v1',
  );
  
  // Storage Keys
  static const String tokenKey = 'ff_auth_token';
  static const String userKey = 'ff_user_data';
  
  // Design System
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 16.0;
  static const double borderRadiusLarge = 24.0;
  static const double defaultPadding = 16.0;
}
