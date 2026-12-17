import 'package:flutter/material.dart';

class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Give Feedback"),
        backgroundColor: const Color(0xFF2FBF71),
      ),
      body: const Center(
        child: Text(
          "Send your feedback to improve app",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
