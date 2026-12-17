import 'package:firebase_auth/firebase_auth.dart';

class PhoneAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? verificationId;

  ////////////////////////////////////////////////////
  /// SEND OTP
  ////////////////////////////////////////////////////

  Future<void> sendOtp({
    required String phone,
    required Function(String) codeSent,
    required Function(String) error,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: "+91$phone",
      verificationCompleted: (PhoneAuthCredential credential) async {
        await _auth.signInWithCredential(credential);
      },
      verificationFailed: (FirebaseAuthException e) {
        error(e.message ?? "Verification failed");
      },
      codeSent: (String verId, int? resendToken) {
        verificationId = verId;
        codeSent(verId);
      },
      codeAutoRetrievalTimeout: (String verId) {
        verificationId = verId;
      },
    );
  }

  ////////////////////////////////////////////////////
  /// VERIFY OTP
  ////////////////////////////////////////////////////

  Future<UserCredential?> verifyOtp(String otp) async {
    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId!,
        smsCode: otp,
      );

      return await _auth.signInWithCredential(credential);
    } catch (e) {
      return null;
    }
  }
}
