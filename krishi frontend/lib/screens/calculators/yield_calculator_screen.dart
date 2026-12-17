import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class YieldCalculatorScreen extends StatefulWidget {
  const YieldCalculatorScreen({super.key});

  @override
  State<YieldCalculatorScreen> createState() => _YieldCalculatorScreenState();
}

class _YieldCalculatorScreenState extends State<YieldCalculatorScreen> {
  final Color primaryGreen = const Color(0xFF2FA36B);
  final Color lightGreenBg = const Color(0xFFF0FBF6);

  String selectedCrop = "Tomato";
  String selectedUnit = "Acre";

  final TextEditingController landSizeController = TextEditingController();
  final TextEditingController seedsController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  double estimatedYield = 0;
  double marketValue = 0;

  // Average data (dummy but realistic)
  Map<String, double> cropYieldPerAcre = {
    "Tomato": 245, // quintal per acre → 2450 kg
    "Wheat": 180,
    "Potato": 300,
    "Onion": 220,
  };

  Map<String, double> cropMarketRate = {
    "Tomato": 35, // Rs per kg
    "Wheat": 28,
    "Potato": 20,
    "Onion": 30,
  };

  void calculateYield() {
    double landSize = double.tryParse(landSizeController.text) ?? 0;

    double baseYield = cropYieldPerAcre[selectedCrop]! * 10; // Quintal → kg
    double totalYield = landSize * baseYield;

    double rate = cropMarketRate[selectedCrop]!;
    double totalValue = totalYield * rate;

    setState(() {
      estimatedYield = totalYield;
      marketValue = totalValue;
    });
  }

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      dateController.text = DateFormat("MM/dd/yyyy").format(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: lightGreenBg,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: lightGreenBg,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Yield Calculator",
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.help_outline, color: Colors.black),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Input Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Select Crop"),
                  const SizedBox(height: 6),
                  buildDropdown(
                      value: selectedCrop,
                      items: cropYieldPerAcre.keys.toList(),
                      onChanged: (v) {
                        setState(() => selectedCrop = v);
                      }),
                  const SizedBox(height: 16),
                  const Text("Land Size"),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: buildInputField(
                          controller: landSizeController,
                          hint: "Enter size",
                        ),
                      ),
                      const SizedBox(width: 10),
                      buildDropdown(
                        value: selectedUnit,
                        items: const ["Acre", "Hectare"],
                        onChanged: (v) {
                          setState(() => selectedUnit = v);
                        },
                        width: 110,
                      )
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text("Seeds Sown (kg)"),
                  const SizedBox(height: 6),
                  buildInputField(
                    controller: seedsController,
                    hint: "e.g. 50",
                  ),
                  const SizedBox(height: 16),
                  const Text("Expected Harvest Date"),
                  const SizedBox(height: 6),
                  TextField(
                    controller: dateController,
                    readOnly: true,
                    onTap: pickDate,
                    decoration: InputDecoration(
                      hintText: "mm/dd/yyyy",
                      suffixIcon: const Icon(Icons.calendar_today),
                      filled: true,
                      fillColor: const Color(0xFFF7F9FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryGreen,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: calculateYield,
                      icon: const Icon(Icons.calculate),
                      label: const Text(
                        "Calculate Yield",
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Results Card
            if (estimatedYield > 0)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "ESTIMATION RESULTS",
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                    ),
                    const SizedBox(height: 12),

                    // Estimated Yield
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE9F8F1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Color(0xFF2FA36B),
                            child: Icon(Icons.eco, color: Colors.white),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("ESTIMATED YIELD",
                                  style: TextStyle(fontSize: 12)),
                              Text(
                                "${estimatedYield.toStringAsFixed(0)} kg",
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: primaryGreen,
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Market Value
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF1E6),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            backgroundColor: Colors.orange,
                            child:
                                Icon(Icons.currency_rupee, color: Colors.white),
                          ),
                          const SizedBox(width: 10),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("MARKET VALUE"),
                              Text(
                                "₹ ${marketValue.toStringAsFixed(0)} INR",
                                style: const TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.bold),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),
                    const Text(
                      "*Results are based on average crop data and current market trends. Actual values may vary.",
                      style: TextStyle(fontSize: 11, color: Colors.grey),
                    )
                  ],
                ),
              )
          ],
        ),
      ),
    );
  }

  Widget buildInputField(
      {required TextEditingController controller, required String hint}) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF7F9FA),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget buildDropdown(
      {required String value,
      required List<String> items,
      required Function(String) onChanged,
      double? width}) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F9FA),
        borderRadius: BorderRadius.circular(14),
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
    );
  }
}
