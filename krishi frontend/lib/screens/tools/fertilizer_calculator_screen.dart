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
  final TextEditingController _cropTypeController = TextEditingController();
  final TextEditingController _soilPhController = TextEditingController();
  final TextEditingController _areaSizeController = TextEditingController();
  final TextEditingController _nitrogenController = TextEditingController();
  final TextEditingController _phosphorusController = TextEditingController();
  final TextEditingController _potassiumController = TextEditingController();

  bool _isLoading = false;
  Map<String, dynamic>? _results;
  String? _soilAnalysis;

  final List<String> _cropTypes = [
    'Rice',
    'Wheat',
    'Maize',
    'Cotton',
    'Sugarcane',
    'Potato',
    'Tomato',
    'Onion',
    'Vegetables'
  ];

  Future<void> _calculateFertilizer() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _results = null;
      _soilAnalysis = null;
    });

    try {
      final api = ApiService();
      final calculatorResponse = await api.getFertilizerRecommendation({
        'crop_type': _cropTypeController.text.toLowerCase() == 'maize'
            ? 'corn'
            : _cropTypeController.text,
        'land_area': double.parse(_areaSizeController.text),
        'land_unit': 'acre',
      });

      if (calculatorResponse?.statusCode != 200) {
        throw StateError('Fertilizer calculation failed. Please try again.');
      }

      final calculatorData =
          Map<String, dynamic>.from(calculatorResponse!.data as Map);
      final requirements = Map<String, dynamic>.from(
          calculatorData['total_requirements'] as Map);
      final recommendations = List<Map<String, dynamic>>.from(
          calculatorData['recommendations'] as List);
      if (recommendations.isEmpty) {
        throw StateError('No fertilizer recommendation was returned.');
      }

      final soilResponse = await api.analyzeSoil({
        'ph_level': double.parse(_soilPhController.text),
        'nitrogen': _parseOptionalNumber(_nitrogenController.text),
        'phosphorus': _parseOptionalNumber(_phosphorusController.text),
        'potassium': _parseOptionalNumber(_potassiumController.text),
      });
      if (soilResponse?.statusCode != 200) {
        throw StateError('Soil analysis failed. Please try again.');
      }

      final soilData = Map<String, dynamic>.from(soilResponse!.data as Map);
      final bestRecommendation = recommendations.first;
      final schedule = List<Map<String, dynamic>>.from(
        calculatorData['application_schedule'] as List,
      );
      final soilNotes = <String>[
        ...List<String>.from(soilData['recommendations'] as List? ?? const []),
        ...List<String>.from(soilData['deficiencies'] as List? ?? const []),
        ...List<String>.from(soilData['excesses'] as List? ?? const []),
      ];

      if (!mounted) return;
      setState(() {
        _results = {
          'crop_type': calculatorData['crop'],
          'area_size': double.parse(_areaSizeController.text),
          'fertilizer_requirements': {
            ...requirements,
            'npk_ratio':
                '${requirements['nitrogen_kg']}-${requirements['phosphorus_kg']}-${requirements['potassium_kg']}',
          },
          'recommended_fertilizer': {
            'type': bestRecommendation['fertilizer'],
            'amount_kg': bestRecommendation['quantity_kg'],
            'supplement': 'NPK ratio ${bestRecommendation['npk_ratio']}',
          },
          'application_schedule': schedule
              .map((item) =>
                  '${item['stage']}: ${item['percentage']}% — ${item['timing']}')
              .toList(),
        };
        _soilAnalysis = [
          'Soil status: ${soilData['overall_status'] ?? 'Unknown'}',
          ...soilNotes,
        ].join('\n');
      });
    } catch (e) {
      if (mounted) {
        _showError(
          e is StateError
              ? e.message.toString()
              : 'Unable to reach the backend. Check your connection and try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  double? _parseOptionalNumber(String value) =>
      value.trim().isEmpty ? null : double.parse(value);

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    _cropTypeController.dispose();
    _soilPhController.dispose();
    _areaSizeController.dispose();
    _nitrogenController.dispose();
    _phosphorusController.dispose();
    _potassiumController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: const Text(
          "Fertilizer Calculator",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Calculate optimal fertilizer requirements for your crop",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _cropTypeController.text.isNotEmpty
                        ? _cropTypeController.text
                        : null,
                    decoration: InputDecoration(
                      labelText: "Crop Type",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    items: _cropTypes.map((crop) {
                      return DropdownMenuItem(
                        value: crop,
                        child: Text(crop),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _cropTypeController.text = value!;
                      });
                    },
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please select a crop type';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _soilPhController,
                    label: "Soil pH Level",
                    hint: "e.g., 6.5",
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      final ph = double.tryParse(value);
                      if (ph == null || !ph.isFinite || ph < 0 || ph > 14) {
                        return 'Enter valid pH (0-14)';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _areaSizeController,
                    label: "Area Size (acres)",
                    hint: "e.g., 1.5",
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Required';
                      }
                      final area = double.tryParse(value);
                      if (area == null || !area.isFinite || area <= 0) {
                        return 'Enter valid area size';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _nitrogenController,
                    label: "Current Nitrogen Level (kg/ha)",
                    hint: "Optional",
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        final n = double.tryParse(value);
                        if (n == null || !n.isFinite || n < 0) {
                          return 'Enter valid nitrogen level';
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _phosphorusController,
                    label: "Current Phosphorus Level (kg/ha)",
                    hint: "Optional",
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        final p = double.tryParse(value);
                        if (p == null || !p.isFinite || p < 0) {
                          return 'Enter valid phosphorus level';
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _potassiumController,
                    label: "Current Potassium Level (kg/ha)",
                    hint: "Optional",
                    validator: (value) {
                      if (value != null && value.isNotEmpty) {
                        final k = double.tryParse(value);
                        if (k == null || !k.isFinite || k < 0) {
                          return 'Enter valid potassium level';
                        }
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _calculateFertilizer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1F8F5F),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "Calculate Fertilizer",
                              style:
                                  TextStyle(fontSize: 16, color: Colors.white),
                            ),
                    ),
                  ),
                ],
              ),
            ),
            if (_results != null) ...[
              const SizedBox(height: 32),
              _buildResults(),
              if (_soilAnalysis != null && _soilAnalysis!.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  _soilAnalysis!,
                  style: const TextStyle(color: Colors.black87, height: 1.4),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        filled: true,
        fillColor: Colors.white,
      ),
      keyboardType: TextInputType.number,
      validator: validator,
    );
  }

  Widget _buildResults() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Fertilizer Requirements for ${_results!['crop_type']}",
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          _buildResultItem("Area Size", "${_results!['area_size']} acres"),
          const SizedBox(height: 16),
          const Text(
            "Required Nutrients (kg)",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          _buildResultItem("Nitrogen",
              "${_results!['fertilizer_requirements']['nitrogen_kg']} kg"),
          _buildResultItem("Phosphorus",
              "${_results!['fertilizer_requirements']['phosphorus_kg']} kg"),
          _buildResultItem("Potassium",
              "${_results!['fertilizer_requirements']['potassium_kg']} kg"),
          const SizedBox(height: 16),
          const Text(
            "Recommended Fertilizer",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE9F5EE),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _results!['recommended_fertilizer']['type'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                    "Amount: ${_results!['recommended_fertilizer']['amount_kg']} kg"),
                const SizedBox(height: 4),
                Text(
                  _results!['recommended_fertilizer']['supplement'],
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            "Application Schedule",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          ...(_results!['application_schedule'] as List)
              .map((schedule) => Container(
                    margin: const EdgeInsets.only(bottom: 4),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F8FF),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      "• $schedule",
                      style: const TextStyle(fontSize: 14),
                    ),
                  )),
        ],
      ),
    );
  }

  Widget _buildResultItem(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(
            value,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
