import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/google_auth_service.dart';

final ApiService _apiService = ApiService();
final GoogleAuthService _googleAuthService = GoogleAuthService();

/// AUTH STATE PROVIDER

class AuthProvider extends ChangeNotifier {
  bool _isLoggedIn = false;
  bool _isLoading = true;
  String? _token;
  UserModel? _user;

  // ================= GETTERS =================

  bool get isLoggedIn => _isLoggedIn;
  bool get isLoading => _isLoading;
  String? get token => _token;
  UserModel? get user => _user;

// ================= CONSTRUCTOR =================

  AuthProvider() {
    checkLogin();
  }

////////////////////////////////////////////////////////////
  /// AUTO LOGIN CHECK (APP START)
////////////////////////////////////////////////////////////

  Future<void> checkLogin() async {
    _isLoading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();

    /// ✅ correct key
    final token = prefs.getString("access_token");

    if (token != null) {
      _token = token;

      final response = await _apiService.getProfile();

      if (response != null && response.statusCode == 200) {
        _isLoggedIn = true;
        _user = UserModel.fromJson(response.data);
      } else {
        _isLoggedIn = false;
      } // auto cleanup
    } else {
      _isLoggedIn = false;
    }

    _isLoading = false;
    notifyListeners();
  }
////////////////////////////////////////////////////////////
  /// LOGIN SUCCESS (OTP / EMAIL / GOOGLE)
////////////////////////////////////////////////////////////

  Future<void> loginSuccess(
    String accessToken,
    String refreshToken,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("access_token", accessToken);
    await prefs.setString("refresh_token", refreshToken);

    _token = accessToken;
    _isLoggedIn = true;

    await fetchProfile();

    notifyListeners();
  }

////////////////////////////////////////////////////////////
  /// FETCH PROFILE FROM BACKEND
////////////////////////////////////////////////////////////

  Future<void> fetchProfile() async {
    try {
      final response = await _apiService.getProfile();

      if (response != null && response.statusCode == 200) {
        final Map<String, dynamic> data =
            Map<String, dynamic>.from(response.data);

        _user = UserModel.fromJson(data);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("PROFILE FETCH ERROR: $e");
    }
  }

////////////////////////////////////////////////////////////
  /// LOAD USER MANUALLY
////////////////////////////////////////////////////////////

  Future<void> loadUser() async {
    try {
      final response = await _apiService.getProfile();

      if (response != null && response.data != null) {
        final Map<String, dynamic> data =
            Map<String, dynamic>.from(response.data);

        _user = UserModel.fromJson(data);
        notifyListeners();
      }
    } catch (e) {
      debugPrint("LOAD USER ERROR: $e");
    }
  }

////////////////////////////////////////////////////////////
  /// LOGOUT
////////////////////////////////////////////////////////////

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove("access_token");
    await prefs.remove("refresh_token");

    _isLoggedIn = false;
    _user = null;

    /// ✅ Sign out from Google (no Firebase)
    await _googleAuthService.signOut();

    notifyListeners();
  }
}
