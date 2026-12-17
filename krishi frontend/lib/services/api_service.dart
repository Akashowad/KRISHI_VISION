import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../config/api_config.dart';

class ApiService {
  /// ===============================
  /// SINGLETON (Professional Pattern)
  /// ===============================
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;

  late final Dio _dio;
  static const int maxRetries = 3;
  static const Duration requestTimeout =
      Duration(seconds: 30); // Increased for ML

  ApiService._internal() {
    /// ✅ INIT DIO with improved timeouts for ML/heavy ops
    _dio = Dio(
      BaseOptions(
        baseUrl: ApiConfig.baseUrl,
        connectTimeout: requestTimeout,
        receiveTimeout: requestTimeout,
        sendTimeout: requestTimeout,
        headers: {
          "Content-Type": "application/json",
          "ngrok-skip-browser-warning": "69420",
        },
        responseType: ResponseType.json,
      ),
    );

    /// ✅ TOKEN + RETRY + OFFLINE INTERCEPTOR
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Check connectivity
          final dynamic connectivityResult =
              await Connectivity().checkConnectivity();
          final hasConnection = connectivityResult is List<ConnectivityResult>
              ? !connectivityResult.contains(ConnectivityResult.none)
              : connectivityResult != ConnectivityResult.none;
          if (!hasConnection) {
            return handler.reject(DioException(
              requestOptions: options,
              type: DioExceptionType.connectionTimeout,
              error: 'No internet connection',
            ));
          }

          final prefs = await SharedPreferences.getInstance();
          final token = prefs.getString("access_token");
          if (token != null && token.isNotEmpty) {
            options.headers["Authorization"] = "Bearer $token";
          }

          handler.next(options);
        },
        onResponse: (response, handler) {
          if (kDebugMode) {
            debugPrint(
                "✅ ${response.statusCode} ${response.requestOptions.path}");
          }
          handler.next(response);
        },
        onError: (DioException error, handler) async {
          if (kDebugMode) {
            debugPrint(
              "API error ${error.response?.statusCode ?? 'NET'} ${error.requestOptions.path}",
            );
          }

          // Auto-retry for transient errors (5xx, timeout, no connection)
          if (error.type == DioExceptionType.connectionTimeout ||
              error.type == DioExceptionType.sendTimeout ||
              error.type == DioExceptionType.receiveTimeout ||
              (error.response?.statusCode ?? 0) >= 500 ||
              (error.type == DioExceptionType.connectionError)) {
            final retryCount = error.requestOptions.extra['retryCount'] ?? 0;
            if (retryCount < maxRetries) {
              await Future.delayed(Duration(
                  seconds: (retryCount + 1) * 2)); // Exponential backoff
              error.requestOptions.extra['retryCount'] = retryCount + 1;
              return handler.resolve(await _dio.fetch(error.requestOptions));
            }
          }

          // Refresh token on 401 (except login/refresh)
          if (error.response?.statusCode == 401 &&
              !error.requestOptions.path.contains('refresh')) {
            if (await _refreshToken()) {
              // Retry original request with new token
              return handler.resolve(await _dio.fetch(error.requestOptions));
            }
          }

          handler.next(error);
        },
      ),
    );

    // HTTP adapter for Flutter Web CORS/proxy
    // Removed because IOHttpClientAdapter is not supported on web and causes type errors.
  }

  // =====================================================
  // REFRESH TOKEN (Silent)
  // =====================================================
  Future<bool> _refreshToken() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final refreshToken = prefs.getString("refresh_token") ?? '';

      if (refreshToken.isEmpty) return false;

      final response = await Dio().post(
        "${ApiConfig.baseUrl}/auth/refresh",
        data: {"refresh_token": refreshToken},
      );

      final newAccess = response.data["access_token"];
      if (newAccess != null) {
        await prefs.setString("access_token", newAccess);
        return true;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // =====================================================
  // Common GET/POST helpers with full error handling
  // =====================================================
  Future<Response?> get(String path, {Map<String, dynamic>? query}) async {
    try {
      return await _dio.get(path, queryParameters: query);
    } on DioException catch (e) {
      _handleError(e);
      return null;
    }
  }

  Future<Response?> post(String path, {dynamic data, Options? options}) async {
    try {
      return await _dio.post(path, data: data, options: options);
    } on DioException catch (e) {
      _handleError(e);
      return null;
    }
  }

  // =====================================================
  // Auth APIs
  // =====================================================
  Future<bool> sendOtp(String name, String phone) async =>
      await post("/auth/send-otp", data: {"name": name, "phone": phone}) !=
      null;

  Future<Response?> verifyOtp(String phone, String otp) async {
    final res =
        await post("/auth/verify-otp", data: {"phone": phone, "otp": otp});
    if (res != null && res.statusCode == 200) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("access_token", res.data["access_token"] ?? "");
      await prefs.setString("refresh_token", res.data["refresh_token"] ?? "");
    }
    return res;
  }

  Future<Response?> googleLogin(String idToken) async =>
      await post("/auth/google-login", data: {"id_token": idToken});

  Future<Response?> getProfile() async => await get("/auth/profile");

  // =====================================================
  // ML/Diagnosis (Long timeout)
  // =====================================================
  Future<Response?> diagnoseCropBytes(Uint8List imageBytes,
      {String filename = 'crop.jpg'}) async {
    try {
      final compressedBytes =
          await compute(_compressImageForUpload, imageBytes);
      final formData = FormData.fromMap({
        'file': MultipartFile.fromBytes(compressedBytes, filename: filename),
      });
      return await _dio.post('/diagnosis/scan-leaf',
          data: formData, options: Options(contentType: 'multipart/form-data'));
    } catch (e) {
      if (kDebugMode) {
        debugPrint('DiagnoseCrop error: $e');
      }
      return null;
    }
  }

  // =====================================================
  // Other APIs
  // =====================================================
  Future<Response?> analyzeSoil(Map<String, dynamic> data) async =>
      await post('/recommend/soil-analysis', data: data);

  Future<Response?> getFertilizerRecommendation(
          Map<String, dynamic> data) async =>
      await post('/recommend/fertilizer-calculator', data: data);

  Future<Response?> getWeather(String city) async =>
      await get('/weather/$city');

  Future<Response?> askChatbot(Map<String, dynamic> data) async =>
      await post('/chatbot/ask', data: data);

  // =====================================================
  // Crop Management
  // =====================================================
  Future<Response?> getCrops() async => await get('/crops/');

  Future<Response?> addCrop(Map<String, dynamic> data) async =>
      await post('/crops/', data: data);

  Future<Response?> deleteCrop(String cropId) async {
    try {
      return await _dio.delete('/crops/$cropId');
    } on DioException catch (e) {
      _handleError(e);
      return null;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove("access_token");
    await prefs.remove("refresh_token");
  }

  // Error handler with user-friendly messages
  void _handleError(DioException e) {
    String message;
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        message = 'Request timeout. Check connection or try again.';
        break;
      case DioExceptionType.badResponse:
        message = 'Server error (${e.response?.statusCode}). Please try later.';
        break;
      case DioExceptionType.connectionError:
        message = 'No internet connection.';
        break;
      default:
        message = 'Network error. Please check your connection.';
    }
    if (kDebugMode) {
      debugPrint('API Error: $message');
    }
  }

  static Future<List<int>> _compressImageForUpload(Uint8List imageBytes) async {
    final originalImage = img.decodeImage(imageBytes);
    if (originalImage == null) throw Exception("Failed to decode image");
    final resized = img.copyResize(originalImage, width: 800, height: 800);
    return img.encodeJpg(resized, quality: 70);
  }
}
