import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class FertilizerCalculatorScreen extends StatefulWidget {
  const FertilizerCalculatorScreen({super.key});

  @override
  State<FertilizerCalculatorScreen> createState() =>
      _FertilizerCalculatorScreenState();
}

class _FertilizerCalculatorScreenState
    extends State<FertilizerCalculatorScreen> {
  final _formKey = GlobalKey<FormState>();
  String selectedCrop = "wheat";
  String selectedUnit = "acre";

  final TextEditingController landAreaController =
      TextEditingController(text: "1.5");

  bool _isLoading = false;
  Map<String, dynamic>? _result;
  String? _errorMessage;

  final Color primaryGreen = const Color(0xFF2E8B57);

  final List<String> crops = [
    "wheat",
    "rice",
    "corn",
    "cotton",
    "sugarcane",
    "potato",
    "tomato",
    "onion"
  ];

  final List<String> units = ["acre", "hectare"];

  Future<void> calculateFertilizer() async {
    if (!_formKey.currentState!.validate()) return;

    final landArea = double.parse(landAreaController.text.trim());
    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _result = null;
    });

    try {
      final data = {
        "crop_type": selectedCrop,
        "land_area": landArea,
        "land_unit": selectedUnit,
      };

      final response = await ApiService().getFertilizerRecommendation(data);

      if (!mounted) return;
      if (response != null && response.statusCode == 200) {
        setState(() {
          _result = Map<String, dynamic>.from(response.data as Map);
        });
      } else {
        setState(() {
          _errorMessage = "Failed to get fertilizer recommendation";
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = "Could not process the fertilizer recommendation.";
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    landAreaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6FAF7),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text("Fertilizer Calculator"),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(Icons.help_outline),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Banner
            Container(
              height: 140,
              width: double.infinity,
              decoration: BoxDecoration(
                color: primaryGreen,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                      color: Colors.black12,
                      blurRadius: 8,
                      offset: Offset(0, 3)),
                ],
              ),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.7),
                      Colors.transparent,
                    ],
                  ),
                ),
                padding: const EdgeInsets.all(16),
                alignment: Alignment.bottomLeft,
                child: const Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Precision Nutrient Calculator",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Optimize NPK ratios for max yield & soil health",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              "Crop & Land Details",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Form(
              key: _formKey,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: selectedCrop,
                      decoration: const InputDecoration(
                        labelText: "Crop Type",
                      ),
                      items: crops
                          .map((crop) => DropdownMenuItem(
                                value: crop,
                                child: Text(crop.toUpperCase()),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedCrop = value!;
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            key: const ValueKey("land-area-field"),
                            controller: landAreaController,
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            decoration:
                                const InputDecoration(labelText: "Land Area"),
                            validator: (value) {
                              final area = double.tryParse(value?.trim() ?? "");
                              if (area == null ||
                                  !area.isFinite ||
                                  area <= 0 ||
                                  area > 1000000) {
                                return "Enter an area greater than 0 and at most 1,000,000";
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedUnit,
                            decoration:
                                const InputDecoration(labelText: "Unit"),
                            items: units
                                .map((unit) => DropdownMenuItem(
                                      value: unit,
                                      child: Text(unit.toUpperCase()),
                                    ))
                                .toList(),
                            onChanged: (value) {
                              setState(() {
                                selectedUnit = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            GestureDetector(
              onTap: _isLoading ? null : calculateFertilizer,
              child: Container(
                width: double.infinity,
                height: 52,
                decoration: BoxDecoration(
                  color: _isLoading ? Colors.grey : primaryGreen,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Center(
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          "Calculate Fertilizer Requirements",
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600),
                        ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            if (_result != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F6EF),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Fertilizer Requirements for ${_result!['crop'].toString().toUpperCase()}",
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      "Total Nutrient Requirements:",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _NpkCard(
                          title: "Nitrogen (N)",
                          value:
                              "${_result!['total_requirements']['nitrogen_kg']} kg",
                        ),
                        _NpkCard(
                          title: "Phosphorus (P)",
                          value:
                              "${_result!['total_requirements']['phosphorus_kg']} kg",
                        ),
                        _NpkCard(
                          title: "Potassium (K)",
                          value:
                              "${_result!['total_requirements']['potassium_kg']} kg",
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Recommended Fertilizers:",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    ...(_result!['recommendations'] as List)
                        .map((rec) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    rec['fertilizer'],
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                      "Quantity: ${rec['quantity_kg'].toStringAsFixed(1)} kg (${rec['quantity_bags'].toStringAsFixed(1)} bags)"),
                                  Text("NPK Ratio: ${rec['npk_ratio']}"),
                                ],
                              ),
                            )),
                    const SizedBox(height: 16),
                    const Text(
                      "Application Schedule:",
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    ...(_result!['application_schedule'] as List)
                        .map((schedule) => Container(
                              margin: const EdgeInsets.only(bottom: 4),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(schedule['stage']),
                                  Text(
                                      "${schedule['percentage']}% - ${schedule['timing']}"),
                                ],
                              ),
                            )),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NpkCard extends StatelessWidget {
  final String title;
  final String value;

  const _NpkCard({required this.title, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
