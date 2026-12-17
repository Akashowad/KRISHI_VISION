import 'package:flutter/material.dart';

class SoilTestingScreen extends StatelessWidget {
  const SoilTestingScreen({super.key});

  static const Color primaryGreen = Color(0xFF1F8F5F);
  static const Color lightGreen = Color(0xFFE8F5EE);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Soil Testing & Health",
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------------- How to Collect Soil Sample ----------------
            const Text(
              "How to collect soil sample",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _stepCard(
                  image: "assets/images/soil1.png",
                  title: "1. Dig V-shape",
                  subtitle: "Clear surface and dig 6 inches",
                ),
                _stepCard(
                  image: "assets/images/soil2.png",
                  title: "2. Slice soil",
                  subtitle: "Take a 1-inch thick slice",
                ),
                _stepCard(
                  image: "assets/images/soil3.png",
                  title: "3. Mix & Bag",
                  subtitle: "Combine samples from 10 spots",
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ---------------- Estimated Soil Health ----------------
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: lightGreen,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Estimated Soil Health",
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      Text(
                        "Excellent (84/100)",
                        style: TextStyle(
                            color: primaryGreen, fontWeight: FontWeight.w600),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  LinearProgressIndicator(
                    value: 0.84,
                    minHeight: 10,
                    borderRadius: BorderRadius.circular(8),
                    backgroundColor: Colors.grey.shade300,
                    color: primaryGreen,
                  ),
                  const SizedBox(height: 8),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text("POOR"),
                      Text("FAIR"),
                      Text("GOOD"),
                      Text("EXCELLENT"),
                    ],
                  )
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ---------------- Record Soil Health ----------------
            const Text(
              "Record Soil Health",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),

            _inputField("pH Level", "6.8"),
            _inputField("Organic Carbon (%)", "0.75"),
            _inputField("Phosphorus (kg/ha)", "e.g. 22.0"),
            _inputField("Potassium (kg/ha)", "e.g. 150.0"),

            const SizedBox(height: 20),

            // ---------------- Upload Lab Report ----------------
            GestureDetector(
              onTap: () {
                // yaha file picker later connect kar sakta hai
              },
              child: Container(
                height: 55,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: primaryGreen, width: 1.5),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.upload_file, color: primaryGreen),
                    SizedBox(width: 8),
                    Text(
                      "Upload Lab Report",
                      style: TextStyle(
                          color: primaryGreen, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 6),
            const Center(
              child: Text(
                "PDF, PNG or JPG supported (Max 5MB)",
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),

            const SizedBox(height: 28),

            // ---------------- Analyze Button ----------------
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  // Yaha ML ya result screen ka navigation baad me
                },
                child: const Text(
                  "Analyze Soil Health",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- Widgets ----------------

  static Widget _stepCard({
    required String image,
    required String title,
    required String subtitle,
  }) {
    return SizedBox(
      width: 100,
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              image,
              height: 90,
              width: 90,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(height: 6),
          Text(title,
              style:
                  const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  static Widget _inputField(String label, String hint) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style:
                  const TextStyle(fontWeight: FontWeight.w500, fontSize: 14)),
          const SizedBox(height: 6),
          TextField(
            decoration: InputDecoration(
              hintText: hint,
              suffixIcon: const Icon(Icons.help_outline, size: 18),
              filled: true,
              fillColor: const Color(0xFFF6F9F7),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
