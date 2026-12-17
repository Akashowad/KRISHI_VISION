import 'package:flutter/material.dart';

import '../../services/api_service.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  static const Color primaryGreen = Color(0xFF1F8F5F);
  static const Color bgColor = Color(0xFFF7F9FA);

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _weather;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadWeather();
  }

  Future<void> _loadWeather() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final response = await ApiService().getWeather("New Delhi");
    if (!mounted) return;

    if (response != null && response.statusCode == 200) {
      setState(() {
        _weather = Map<String, dynamic>.from(response.data);
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = "Unable to load weather right now.";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final city = _weather?["city"]?.toString() ?? "New Delhi";
    final temperature = (_weather?["temperature"] as num?)?.round();
    final humidity = (_weather?["humidity"] as num?)?.round();
    final windSpeed = (_weather?["wind_speed"] as num?)?.toStringAsFixed(1);
    final pressure = _weather?["pressure"]?.toString() ?? "--";
    final description = _weather?["description"]?.toString() ?? "Weather";

    return Scaffold(
      backgroundColor: WeatherScreen.bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: WeatherScreen.bgColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          children: [
            Text(
              city,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              DateTime.now().toLocal().toString().split(" ").first,
              style: const TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.black),
            onPressed: _loadWeather,
          )
        ],
      ),
      body: _buildBody(temperature, description, humidity, windSpeed, pressure),
    );
  }

  Widget _buildBody(
    int? temperature,
    String description,
    int? humidity,
    String? windSpeed,
    String pressure,
  ) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, color: Colors.grey, size: 56),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadWeather,
                child: const Text("Try Again"),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 30),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE9F4FF), Colors.white],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Icon(Icons.wb_sunny, color: Colors.amber, size: 90),
                const SizedBox(height: 12),
                Text(
                  "${temperature ?? "--"}°",
                  style: const TextStyle(
                    fontSize: 64,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(color: Colors.grey, fontSize: 14),
                ),
                const SizedBox(height: 16),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F6EE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified,
                          size: 18, color: WeatherScreen.primaryGreen),
                      SizedBox(width: 6),
                      Text(
                        "Check before spraying",
                        style: TextStyle(
                          color: WeatherScreen.primaryGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              infoCard("HUMIDITY", "${humidity ?? "--"}%", Icons.water_drop),
              const SizedBox(width: 12),
              infoCard("WIND", "${windSpeed ?? "--"} m/s", Icons.air),
              const SizedBox(width: 12),
              infoCard("PRESSURE", pressure, Icons.speed),
            ],
          ),
          const SizedBox(height: 20),
          _sprayAdvisory(),
          const SizedBox(height: 24),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Hourly Outlook",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              Icon(Icons.trending_up, color: Colors.grey),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 110,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                forecastCard(
                    "NOW", "${temperature ?? "--"}°", Icons.wb_sunny, true),
                forecastCard(
                    "+1H", "${temperature ?? "--"}°", Icons.wb_sunny, false),
                forecastCard(
                    "+2H", "${temperature ?? "--"}°", Icons.wb_cloudy, false),
                forecastCard(
                    "+3H", "${temperature ?? "--"}°", Icons.cloud, false),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _cropHealthOutlook(),
        ],
      ),
    );
  }

  Widget _sprayAdvisory() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE6F6EE),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: WeatherScreen.primaryGreen,
                child: Icon(Icons.bug_report, color: Colors.white, size: 18),
              ),
              SizedBox(width: 10),
              Text(
                "Spray Advisory",
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: WeatherScreen.primaryGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              "CHECK",
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
          )
        ],
      ),
    );
  }

  Widget _cropHealthOutlook() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: WeatherScreen.primaryGreen,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.settings, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Crop Health Outlook",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  "Use today's weather before irrigation or spray decisions",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
        ],
      ),
    );
  }

  static Widget infoCard(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 4)],
        ),
        child: Column(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFE9F4FF),
              child: Icon(icon, color: WeatherScreen.primaryGreen),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: const TextStyle(color: Colors.grey, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  static Widget forecastCard(
      String time, String temp, IconData icon, bool isActive) {
    return Container(
      width: 80,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFFE6F6EE) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isActive
            ? Border.all(color: WeatherScreen.primaryGreen, width: 2)
            : Border.all(color: Colors.transparent),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            time,
            style: TextStyle(
              color: isActive ? WeatherScreen.primaryGreen : Colors.grey,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Icon(icon, color: Colors.amber),
          const SizedBox(height: 6),
          Text(temp, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
