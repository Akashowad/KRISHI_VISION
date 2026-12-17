import 'package:flutter/material.dart';
import '../../core/routes.dart';
import 'coming_soon_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header
              _buildHeader(context),

              const SizedBox(height: 24),

              // 2. Profile Section
              _buildProfileSection(context),

              const SizedBox(height: 32),

              // 3. Management Section
              _buildSectionTitle("MANAGEMENT"),
              const SizedBox(height: 16),
              _buildMenuItem(
                icon: Icons.eco,
                title: "My Farm & Crops",
                color: const Color(0xFF2FBF71),
                bgColor: const Color(0xFFE6F6EE),
                onTap: () {},
              ),
              const SizedBox(height: 16),
              _buildMenuItem(
                icon: Icons.history_edu,
                title: "Saved Reports & History",
                color: const Color(0xFF2FBF71),
                bgColor: const Color(0xFFE6F6EE),
                onTap: () {},
              ),

              const SizedBox(height: 32),

              // 4. Community Section
              _buildSectionTitle("COMMUNITY"),
              const SizedBox(height: 16),
              _buildMenuItem(
                icon: Icons.people,
                title: "Community Forum",
                color: const Color(0xFF2FBF71),
                bgColor: const Color(0xFFE6F6EE),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const ComingSoonScreen(title: "Community Forum"),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildMenuItem(
                icon: Icons.campaign,
                title: "Recommend to Others",
                color: const Color(0xFF2FBF71),
                bgColor: const Color(0xFFE6F6EE),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const ComingSoonScreen(title: "Recommend to Others"),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildMenuItem(
                icon: Icons.settings,
                title: "Settings",
                color: const Color(0xFF2FBF71),
                bgColor: const Color(0xFFE6F6EE),
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.settings);
                },
              ),
              const SizedBox(height: 16),
              _buildMenuItem(
                icon: Icons.chat_bubble_outline,
                title: "Give Feedback",
                color: const Color(0xFF2FBF71),
                bgColor: const Color(0xFFE6F6EE),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const ComingSoonScreen(title: "Give Feedback"),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildMenuItem(
                icon: Icons.headset_mic,
                title: "Contact Support",
                color: const Color(0xFF2FBF71),
                bgColor: const Color(0xFFE6F6EE),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const ComingSoonScreen(title: "Contact Support"),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _buildMenuItem(
                icon: Icons.info_outline,
                title: "About Krishi Vision",
                color: const Color(0xFF2FBF71),
                bgColor: const Color(0xFFE6F6EE),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const ComingSoonScreen(title: "About Krishi Vision"),
                    ),
                  );
                },
              ),

              const SizedBox(height: 40),

              // 5. Logout Button
              GestureDetector(
                onTap: () async {
                  // 1️⃣ clear login session
                  await context.read<AuthProvider>().logout();

                  // 2️⃣ go to login & remove all previous screens
                  if (!context.mounted) return;
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    AppRoutes.login,
                    (route) => false,
                  );
                },
                child: Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF0F0),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.logout, color: Color(0xFFFF4D4D)),
                      SizedBox(width: 10),
                      Text(
                        "Log Out",
                        style: TextStyle(
                          color: Color(0xFFFF4D4D),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              Center(
                child: Text(
                  "Version 2.4.1 • Made for Farmers",
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Menu",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        IconButton(
          onPressed: () {
            // Since this is likely a tab, we might not want to pop.
            // But if it was pushed, we pop. If it's a tab, this button might just do nothing or switch tab.
            // For now, let's assume it might close if it was a drawer or modal,
            // but since it's a main screen tab, we can maybe leave it empty or switch to home.
            // Based on design typically 'X' implies closing a modal.
            // If it's inside BottomNav, 'X' is a bit weird, but I'll implement 'back' behavior.
            Navigator.maybePop(context);
          },
          icon: const Icon(Icons.close, size: 28),
        ),
      ],
    );
  }

  Widget _buildProfileSection(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final displayName =
        (user?.name.trim().isNotEmpty ?? false) ? user!.name.trim() : "Farmer";

    return Row(
      children: [
        Container(
          height: 64,
          width: 64,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF2FBF71), width: 1.5),
          ),
          child: Container(
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFE8F4EA),
            ),
            child: const Icon(Icons.person, color: Colors.grey, size: 32),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              GestureDetector(
                onTap: () {},
                child: const Row(
                  children: [
                    Text(
                      "View Profile",
                      style: TextStyle(
                        color: Color(0xFF2FBF71),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Icon(
                      Icons.chevron_right,
                      size: 18,
                      color: Color(0xFF2FBF71),
                    )
                  ],
                ),
              ),
            ],
          ),
        )
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Colors.grey,
        letterSpacing: 1.2,
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required Color color,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        color: Colors.transparent, // Make entire row clickable
        child: Row(
          children: [
            Container(
              height: 48,
              width: 48,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: BorderRadius.circular(24), // Circular
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFF1F2937),
                ),
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
          ],
        ),
      ),
    );
  }
}
