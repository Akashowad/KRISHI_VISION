import 'package:flutter/material.dart';
import '../../services/api_service.dart';

import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';

import '../dashboard/weather_screen.dart';
import '../crops/select_crops_screen.dart';
import '../camera/camera_screen.dart';
import '../medicine/medicine_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  static const Color primaryGreen = Color(0xFF1F8F5F);
  static const Color bgColor = Color(0xFFF9FAF9);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  Map<String, dynamic>? _weather;
  bool _isWeatherLoading = true;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AuthProvider>().fetchProfile();
      _loadWeather();
    });
  }

  Future<void> _loadWeather() async {
    setState(() => _isWeatherLoading = true);
    try {
      // Default to New Delhi if location not available
      final response = await ApiService().getWeather("New Delhi");
      if (response != null && response.statusCode == 200) {
        setState(() {
          _weather = response.data;
          _isWeatherLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error loading dashboard weather: $e");
    } finally {
      if (mounted) setState(() => _isWeatherLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    /// Loader while fetching profile
    if (auth.isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: DashboardScreen.bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              //////////////////////////////////////////////////////
              /// HEADER
              //////////////////////////////////////////////////////

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.spa,
                          color: DashboardScreen.primaryGreen),
                      const SizedBox(width: 6),
                      Text(
                        "Hello, ${auth.user?.name ?? "Farmer"} 👋",
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      )
                    ],
                  ),
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(0xFFE6EEF0),
                    child: Icon(Icons.person, color: Colors.grey),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              //////////////////////////////////////////////////////
              /// WEATHER CARD
              //////////////////////////////////////////////////////

              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const WeatherScreen()),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE9F4FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: _isWeatherLoading
                            ? const Center(child: CircularProgressIndicator())
                            : Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF3C7),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(Icons.wb_sunny,
                                        color: Colors.orange, size: 26),
                                  ),
                                  const SizedBox(width: 12),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(_weather?["city"] ?? "New Delhi",
                                          style: const TextStyle(
                                              color: Colors.grey)),
                                      const SizedBox(height: 4),
                                      Text(
                                          "${(_weather?["temperature"] as num?)?.round() ?? "--"}°C",
                                          style: const TextStyle(
                                              fontSize: 24,
                                              fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 4),
                                      Text(
                                          _weather?["description"] ??
                                              "Loading...",
                                          style: const TextStyle(
                                              color: Colors.grey)),
                                    ],
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const SelectCropsScreen()),
                      );
                    },
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: DashboardScreen.primaryGreen,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add, color: Colors.white),
                    ),
                  )
                ],
              ),

              const SizedBox(height: 28),

              //////////////////////////////////////////////////////
              /// SMART DIAGNOSIS FLOW
              //////////////////////////////////////////////////////

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 6),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.bar_chart,
                            color: DashboardScreen.primaryGreen),
                        SizedBox(width: 8),
                        Text(
                          "Smart Diagnosis Flow",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        FlowItem(icon: Icons.camera_alt, title: "Capture Leaf"),
                        Icon(Icons.arrow_forward, color: Colors.grey),
                        FlowItem(icon: Icons.settings, title: "AI Analysis"),
                        Icon(Icons.arrow_forward, color: Colors.grey),
                        FlowItem(
                            icon: Icons.description, title: "Diagnosis Result"),
                      ],
                    ),
                    const SizedBox(height: 18),
                    InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const CameraScreen()),
                        );
                      },
                      child: Container(
                        width: double.infinity,
                        height: 90,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          image: const DecorationImage(
                            image: AssetImage("assets/images/field_diagnosis.jpg"),
                            fit: BoxFit.cover,
                          ),
                          boxShadow: const [
                            BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 3)),
                          ],
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            gradient: LinearGradient(
                              colors: [
                                DashboardScreen.primaryGreen.withValues(alpha: 0.92),
                                DashboardScreen.primaryGreen.withValues(alpha: 0.65),
                              ],
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: const Icon(Icons.camera_alt,
                                    color: Colors.white, size: 24),
                              ),
                              const SizedBox(width: 14),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    "Take a Picture",
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold),
                                  ),
                                  SizedBox(height: 2),
                                  Text(
                                    "Scan leaves for pests & disease",
                                    style: TextStyle(
                                        color: Colors.white70, fontSize: 12),
                                  ),
                                ],
                              ),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Colors.white24,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.arrow_forward,
                                    color: Colors.white, size: 20),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              //////////////////////////////////////////////////////
              /// ACTION BUTTONS
              //////////////////////////////////////////////////////

              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const CameraScreen()),
                        );
                      },
                      child: actionButton(
                        Icons.search,
                        "See Diagnosis",
                        const Color(0xFFE8F3FF),
                        const Color(0xFF3B82F6),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const MedicineScreen()),
                        );
                      },
                      child: actionButton(
                        Icons.medical_services,
                        "Get Medicine",
                        const Color(0xFFFFF1E6),
                        const Color(0xFFFF8C42),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              //////////////////////////////////////////////////////
              /// RECENT REPORTS (EXACT COPY)
              //////////////////////////////////////////////////////

              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Recent Reports",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    "View All",
                    style: TextStyle(
                      color: DashboardScreen.primaryGreen,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 14),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(color: Colors.black12, blurRadius: 6)
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      height: 54,
                      width: 54,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F3EE),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.eco,
                          color: DashboardScreen.primaryGreen, size: 28),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text("Tomato Leaf Spot",
                              style: TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 15)),
                          SizedBox(height: 4),
                          Text("Oct 24, 2023 · 09:40 AM",
                              style:
                                  TextStyle(fontSize: 12, color: Colors.grey)),
                          SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(Icons.check_circle,
                                  color: DashboardScreen.primaryGreen,
                                  size: 14),
                              SizedBox(width: 4),
                              Text("Complete",
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: DashboardScreen.primaryGreen)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 42,
                      width: 42,
                      decoration: const BoxDecoration(
                        color: Colors.black,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.auto_awesome,
                          color: Colors.white, size: 20),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 90),
            ],
          ),
        ),
      ),
    );
  }

  //////////////////////////////////////////////////////
  /// ACTION BUTTON WIDGET
  //////////////////////////////////////////////////////

  static Widget actionButton(
      IconData icon, String title, Color bgColor, Color iconColor) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}

//////////////////////////////////////////////////////
/// FLOW ITEM
//////////////////////////////////////////////////////

class FlowItem extends StatelessWidget {
  final IconData icon;
  final String title;

  const FlowItem({super.key, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(
            color: DashboardScreen.primaryGreen,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: Colors.white),
        ),
        const SizedBox(height: 6),
        Text(title, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
}
