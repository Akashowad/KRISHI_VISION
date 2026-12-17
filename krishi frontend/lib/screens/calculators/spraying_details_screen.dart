import 'package:flutter/material.dart';

class SprayingDetailsScreen extends StatefulWidget {
  const SprayingDetailsScreen({super.key});

  @override
  State<SprayingDetailsScreen> createState() => _SprayingDetailsScreenState();
}

class _SprayingDetailsScreenState extends State<SprayingDetailsScreen> {
  double wind = 12;
  double humidity = 45;
  double temp = 24;

  void refreshLiveData() {
    setState(() {
      wind = 10 + (5 * (DateTime.now().second % 3));
      humidity = 40 + (DateTime.now().second % 10);
      temp = 22 + (DateTime.now().second % 4);
    });
  }

  Widget conditionCard(
      IconData icon, String title, String value, Color bgColor) {
    return Container(
      width: 100,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.green),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontSize: 12)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget timeCard(String time, String status, Color color, IconData icon) {
    return Container(
      width: 90,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4),
        ],
      ),
      child: Column(
        children: [
          Text(time, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.2),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            status,
            style: TextStyle(
                color: color, fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryGreen = Color(0xFF2E9F6E);

    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text("Spraying Details"),
        actions: const [
          Icon(Icons.share),
          SizedBox(width: 12),
          Icon(Icons.info_outline),
          SizedBox(width: 12),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Card
            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                image: const DecorationImage(
                  image: AssetImage("assets/images/spray_farm.jpg"),
                  fit: BoxFit.cover,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 12,
                    bottom: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: primaryGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        "LIVE STATUS",
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Environmental Score
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("ENVIRONMENTAL SCORE",
                      style: TextStyle(color: Colors.green)),
                  const SizedBox(height: 4),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("85% Optimal",
                          style: TextStyle(
                              fontSize: 26, fontWeight: FontWeight.bold)),
                      CircleAvatar(
                        backgroundColor: Color(0xFFE5F5EC),
                        child: Icon(Icons.verified, color: Colors.green),
                      )
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Row(
                    children: [
                      Icon(Icons.location_on, size: 16, color: Colors.grey),
                      SizedBox(width: 4),
                      Text("Punjab, North Farm Section B",
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  GestureDetector(
                    onTap: refreshLiveData,
                    child: Container(
                      height: 48,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: primaryGreen,
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: const Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.refresh, color: Colors.white),
                            SizedBox(width: 6),
                            Text(
                              "Refresh Live Data",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            )
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text("Current Conditions",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                conditionCard(
                    Icons.air, "WIND", "$wind km/h", const Color(0xFFEAF6FF)),
                conditionCard(Icons.water_drop, "HUMIDITY", "$humidity%",
                    const Color(0xFFEAFBF3)),
                conditionCard(Icons.thermostat, "TEMP", "$temp°C",
                    const Color(0xFFFFF2E6)),
              ],
            ),

            const SizedBox(height: 24),

            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("12-Hour Spray Window",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("SCROLL →", style: TextStyle(color: Colors.grey)),
              ],
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 130,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  timeCard("08:00", "SAFE", Colors.green, Icons.check_circle),
                  timeCard("09:00", "SAFE", Colors.green, Icons.check_circle),
                  timeCard(
                      "10:00", "CAUTION", Colors.orange, Icons.warning_amber),
                  timeCard(
                      "11:00", "CAUTION", Colors.orange, Icons.warning_amber),
                  timeCard("12:00", "DANGER", Colors.red, Icons.close),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // AI Pro Tip
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2E9F6E), Color(0xFF3DBE87)],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.psychology, color: Colors.white),
                      SizedBox(width: 6),
                      Text(
                        "AI PRO TIP",
                        style: TextStyle(
                            color: Colors.white, fontWeight: FontWeight.bold),
                      )
                    ],
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Best time to spray is between 6 AM and 9 AM to avoid high wind drift and excessive evaporation.",
                    style: TextStyle(color: Colors.white, fontSize: 15),
                  ),
                  SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Source: Local Meteorology Data",
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        "Read Full Report",
                        style: TextStyle(
                            color: Colors.white,
                            decoration: TextDecoration.underline),
                      ),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
