import 'package:flutter/material.dart';

class RecommendScreen extends StatelessWidget {
  const RecommendScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Recommend to Others"),
        backgroundColor: const Color(0xFF2FBF71),
      ),
      body: const Center(
        child: Text(
          "Invite friends to Krishi Vision 🌱",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
