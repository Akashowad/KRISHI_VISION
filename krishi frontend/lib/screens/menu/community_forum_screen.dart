import 'package:flutter/material.dart';

class CommunityForumScreen extends StatelessWidget {
  const CommunityForumScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Community Forum"),
        backgroundColor: const Color(0xFF2FBF71),
      ),
      body: const Center(
        child: Text(
          "Community Discussions Coming Soon",
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
