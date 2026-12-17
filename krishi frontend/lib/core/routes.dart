import 'package:flutter/material.dart';

import '../screens/settings/settings_screen.dart';
import '../screens/chatbot/ai_chatbot_screen.dart';
import '../screens/calculators/fertilizer_calculator_screen.dart';
import '../screens/calculators/soil_testing_screen.dart';
import '../screens/camera/camera_screen.dart';
import '../screens/community/community_feed_screen.dart';

class AppRoutes {
  static const String dashboard = "/dashboard";
  static const String tools = "/tools";
  static const String menu = "/menu";
  static const String settings = "/settings";
  static const String language = "/language";
  static const String login = "/login";
  static const String chatbot = "/chatbot";
  static const String diagnosis = "/diagnosis";
  static const String fertilizerCalculator = "/fertilizer-calculator";
  static const String soilAnalysis = "/soil-analysis";
  static const String community = "/community";

  // Route generator for settings
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
        );
      case AppRoutes.chatbot:
        return MaterialPageRoute(
          builder: (_) => const AIChatbotScreen(),
        );
      case AppRoutes.diagnosis:
        return MaterialPageRoute(
          builder: (_) => const CameraScreen(),
        );
      case AppRoutes.fertilizerCalculator:
        return MaterialPageRoute(
          builder: (_) => const FertilizerCalculatorScreen(),
        );
      case AppRoutes.soilAnalysis:
        return MaterialPageRoute(
          builder: (_) => const SoilTestingScreen(),
        );
      case AppRoutes.community:
        return MaterialPageRoute(
          builder: (_) => CommunityFeedScreen(),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text("Route not found"),
            ),
          ),
        );
    }
  }
}
