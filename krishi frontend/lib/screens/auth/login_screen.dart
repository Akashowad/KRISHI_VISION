import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/api_service.dart';
import '../../services/google_auth_service.dart';
import '../../providers/auth_provider.dart';
import 'otp_verify_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  bool isLoading = false;

////////////////////////////////////////////////////////////
  /// OTP LOGIN
////////////////////////////////////////////////////////////

  Future<void> _handleLogin() async {
    if (nameController.text.isEmpty || phoneController.text.isEmpty) {
      _showSnack("All fields required");
      return;
    }

    setState(() => isLoading = true);

    try {
      final success = await ApiService().sendOtp(
        nameController.text.trim(),
        phoneController.text.trim(),
      );

      if (!mounted) return;
      setState(() => isLoading = false);

      if (success) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OtpVerifyScreen(phone: phoneController.text.trim()),
          ),
        );
      } else {
        _showSnack("Failed to send OTP");
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => isLoading = false);
      _showSnack("Something went wrong");
    }
  }

////////////////////////////////////////////////////////////
  /// GOOGLE LOGIN (✅ FIXED)
////////////////////////////////////////////////////////////

  Future<void> _handleGoogleLogin() async {
    setState(() => isLoading = true);

    try {
      /// STEP 1 — Google Sign-In
      final idToken = await GoogleAuthService().signInWithGoogle();

      if (!mounted) return;

      if (idToken == null) {
        setState(() => isLoading = false);
        _showSnack("Google Login Cancelled");
        return;
      }

      /// STEP 2 — Backend Login (ONLY ONE CALL)
      final response = await ApiService().googleLogin(idToken);

      if (!mounted) return;
      setState(() => isLoading = false);

      if (response != null && response.statusCode == 200) {
        /// ✅ Notify Auth Provider
        context.read<AuthProvider>().loginSuccess(
              response.data["access_token"],
              response.data["refresh_token"],
            );
      } else {
        _showSnack("Backend Google login failed");
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      _showSnack("Google Login Failed");
      debugPrint("Google Login Error: $e");
    }
  }

////////////////////////////////////////////////////////////
  /// SNACKBAR
////////////////////////////////////////////////////////////

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

////////////////////////////////////////////////////////////
  /// UI
////////////////////////////////////////////////////////////

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8F6),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 60),

              /// LOGO
              Container(
                height: 120,
                width: 120,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    )
                  ],
                ),
                child: const Center(
                  child: Icon(
                    Icons.eco,
                    size: 50,
                    color: Color(0xFF1F7A4D),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                "Krishi Vision",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF134E3A),
                ),
              ),

              const SizedBox(height: 40),

              _buildInput(
                "FULL NAME",
                "John Doe",
                Icons.person_outline,
                nameController,
              ),

              const SizedBox(height: 20),

              Row(
                children: [
                  Container(
                    height: 55,
                    width: 90,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.grey.shade300),
                      color: Colors.white,
                    ),
                    child: const Center(child: Text("+91")),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInput(
                      "MOBILE NUMBER",
                      "00000 00000",
                      Icons.phone_outlined,
                      phoneController,
                      hideLabel: true,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              GestureDetector(
                onTap: isLoading ? null : _handleLogin,
                child: _primaryButton(isLoading, "Login / Sign Up →"),
              ),

              const SizedBox(height: 30),

              const Row(
                children: [
                  Expanded(child: Divider()),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text("OR"),
                  ),
                  Expanded(child: Divider()),
                ],
              ),

              const SizedBox(height: 20),

              GestureDetector(
                onTap: isLoading ? null : _handleGoogleLogin,
                child: Container(
                  height: 55,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.grey.shade300),
                    color: Colors.white,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        'assets/images/google.png',
                        height: 24,
                        width: 24,
                        errorBuilder: (context, error, stackTrace) =>
                            const Icon(Icons.g_mobiledata, size: 28),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        "Continue with Google",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1C2D24),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

////////////////////////////////////////////////////////////
  /// BUTTON
////////////////////////////////////////////////////////////

  Widget _primaryButton(bool loading, String text) {
    return Container(
      height: 60,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: const LinearGradient(
          colors: [Color(0xFF134E3A), Color(0xFF1F7A4D)],
        ),
      ),
      child: Center(
        child: loading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(
                text,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600),
              ),
      ),
    );
  }

////////////////////////////////////////////////////////////
  /// INPUT
////////////////////////////////////////////////////////////

  Widget _buildInput(
    String label,
    String hint,
    IconData icon,
    TextEditingController controller, {
    bool hideLabel = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!hideLabel)
          Text(label,
              style:
                  const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        if (!hideLabel) const SizedBox(height: 8),
        Container(
          height: 55,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade300),
            color: Colors.white,
          ),
          child: Row(
            children: [
              Icon(icon, size: 20, color: Colors.grey),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    hintText: hint,
                    border: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
