import 'package:flutter/material.dart';

class PesticideCalculatorScreen extends StatefulWidget {
  const PesticideCalculatorScreen({super.key});

  @override
  State<PesticideCalculatorScreen> createState() =>
      _PesticideCalculatorScreenState();
}

class _PesticideCalculatorScreenState extends State<PesticideCalculatorScreen> {
  final Color primaryGreen = const Color(0xFF22C55E);
  final Color bgColor = const Color(0xFFF9FAF9);

  String selectedCrop = "Rice (Paddy)";
  String selectedPest = "Aphids";
  String selectedUnit = "Acre";

  final TextEditingController areaController =
      TextEditingController(text: "10");

  double totalPesticide = 0;
  double totalWater = 0;

  void calculate() {
    double area = double.tryParse(areaController.text) ?? 0;

    // Basic formula:
    // 2.5ml per 1L water
    // 20L water per Acre (example standard)
    double waterPerAcre = 20;
    double pesticidePerLiter = 2.5;

    double waterNeeded = area * waterPerAcre;
    double pesticideNeeded = waterNeeded * pesticidePerLiter;

    setState(() {
      totalWater = waterNeeded;
      totalPesticide = pesticideNeeded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Pesticide Calculator",
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Calculation Details",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            const Text(
              "Enter crop and area details for precise dosage.",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 20),

            // Select Crop
            buildDropdown("SELECT CROP", selectedCrop,
                ["Rice (Paddy)", "Wheat", "Tomato", "Potato"], (value) {
              setState(() => selectedCrop = value);
            }),

            const SizedBox(height: 12),

            // Select Pest
            buildDropdown("SELECT PEST/DISEASE", selectedPest,
                ["Aphids", "White Fly", "Thrips", "Caterpillar"], (value) {
              setState(() => selectedPest = value);
            }),

            const SizedBox(height: 12),

            // Area
            const Text("TREATMENT AREA",
                style: TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: areaController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "10.0",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedUnit,
                      items: ["Acre", "Hectare"]
                          .map(
                              (e) => DropdownMenuItem(value: e, child: Text(e)))
                          .toList(),
                      onChanged: (v) {
                        setState(() => selectedUnit = v!);
                      },
                    ),
                  ),
                )
              ],
            ),

            const SizedBox(height: 24),

            // AI Recommendation
            const Row(
              children: [
                Icon(Icons.verified, color: Color(0xFF22C55E)),
                SizedBox(width: 6),
                Text("AI Recommendation",
                    style:
                        TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),

            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Text("PESTICIDE PRODUCT",
                          style: TextStyle(color: Colors.grey)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text("Organic",
                            style: TextStyle(color: Colors.green)),
                      )
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text("Chlorpyrifos 20% EC",
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  const Row(
                    children: [
                      Icon(Icons.water_drop, color: Colors.blue),
                      SizedBox(width: 6),
                      Text("Dosage  "),
                      Text("2.5 ml / 1L Water",
                          style: TextStyle(fontWeight: FontWeight.w600)),
                      Spacer(),
                      Icon(Icons.schedule, color: Colors.orange),
                      SizedBox(width: 6),
                      Text("Every 14 Days",
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Safety Box
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF4CC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning, color: Colors.orange),
                      SizedBox(width: 6),
                      Text("Safety First",
                          style: TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                      "Wear protective gloves, a face mask, and eye protection while mixing and spraying."),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Calculate Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: calculate,
                icon: const Icon(Icons.calculate),
                label: const Text(
                  "Calculate Total Required",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Result Cards
            Row(
              children: [
                Expanded(
                  child: resultCard("TOTAL PESTICIDE", "$totalPesticide ml",
                      Icons.science, Colors.green),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: resultCard("WATER NEEDED", "$totalWater L",
                      Icons.water_drop, Colors.blue),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                "Based on entered area and selected crop & pest. Always re-check the bottle label before use.",
                style: TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildDropdown(String title, String value, List<String> items,
      Function(String) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              items: items
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => onChanged(v!),
            ),
          ),
        ),
      ],
    );
  }

  Widget resultCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 6),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 4),
          Text(value,
              style:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
