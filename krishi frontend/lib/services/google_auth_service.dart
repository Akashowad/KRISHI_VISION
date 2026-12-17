import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  /// Using ONLY Google Sign-In (no Firebase Auth)
  /// This avoids certificate fingerprint issues

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
    serverClientId:
        '759886839324-u9f5n65p22lfkr31rf34eritfbjg1c73.apps.googleusercontent.com',
  );

  /// ================= GOOGLE SIGN IN =================
  /// Returns ID TOKEN (used for backend login)
  /// No Firebase Auth involvement

  Future<String?> signInWithGoogle() async {
    try {
      // STEP 1 — Open Google Account Picker UI
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) return null;

      // STEP 2 — Get authentication tokens
      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      // ✅ Return ID TOKEN (for backend verification)
      return googleAuth.idToken;
    } catch (e) {
      if (kDebugMode) {
        debugPrint("Google Sign-In Error: $e");
      }
      return null;
    }
  }

  /// ================= LOGOUT =================
  Future<void> signOut() async {
    await _googleSignIn.signOut();
  }

  /// ================= GET CURRENT USER =================
  GoogleSignInAccount? get currentUser => _googleSignIn.currentUser;
}
