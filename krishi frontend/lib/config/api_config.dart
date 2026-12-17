class ApiConfig {
  // ============================================
  // ENVIRONMENT CONFIGURATION
  // ============================================

  // Override with --dart-define=API_BASE_URL=https://your-api.example.com.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://172.20.10.7:8010',
  );

  // ============================================
  // API ENDPOINTS
  // ============================================

  static const String authLogin = "/auth/login";
  static const String authRegister = "/auth/register";
  static const String authProfile = "/auth/profile";
  static const String authGoogleLogin = "/auth/google-login";
  static const String authRefresh = "/auth/refresh";
  static const String authLogout = "/auth/logout";

  static const String diagnosisLeaf = "/diagnosis/scan-leaf";
  static const String recommendationFertilizer = "/recommend/fertilizer";
  static const String weatherCity = "/weather";
  static const String chatbotAsk = "/chatbot/ask";
}
