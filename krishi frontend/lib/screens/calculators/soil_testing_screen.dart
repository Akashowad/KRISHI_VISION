import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class SoilTestingScreen extends StatefulWidget {
  const SoilTestingScreen({super.key});

  @override
  State<SoilTestingScreen> createState() => _SoilTestingScreenState();
}

class _SoilTestingScreenState extends State<SoilTestingScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  Map<String, dynamic>? _result;
  String? _errorMessage;

  final TextEditingController _phController = TextEditingController();
  final TextEditingController _nitrogenController = TextEditingController();
  final TextEditingController _phosphorusController = TextEditingController();
  final TextEditingController _potassiumController = TextEditingController();
  final TextEditingController _organicMatterController =
      TextEditingController();
  String _soilType = "loam";

  final List<String> soilTypes = ["clay", "sandy", "loam", "silt", "peat"];

  Future<void> analyzeSoil() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = {
        "ph_level": double.tryParse(_phController.text),
        "nitrogen": double.tryParse(_nitrogenController.text),
        "phosphorus": double.tryParse(_phosphorusController.text),
        "potassium": double.tryParse(_potassiumController.text),
        "organic_matter": double.tryParse(_organicMatterController.text),
        "soil_type": _soilType,
      };

      final response = await ApiService().analyzeSoil(data);

      if (response != null && response.statusCode == 200) {
        setState(() {
          _result = response.data;
        });
      } else {
        setState(() {
          _errorMessage = "Failed to analyze soil";
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Error: ${e.toString()}";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'excellent':
        return Colors.green;
      case 'good':
        return Colors.blue;
      case 'fair':
        return Colors.orange;
      case 'poor':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7FAF8),
      appBar: AppBar(
        title: const Text("Soil Analysis"),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Soil Type Visual Gallery
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _buildSoilCard("soil1.png", "Loam & Alluvial"),
                    const SizedBox(width: 12),
                    _buildSoilCard("soil2.png", "Black & Clay"),
                    const SizedBox(width: 12),
                    _buildSoilCard("soil3.png", "Red & Sandy"),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Enter Soil Test Results",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              Container(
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
                  children: [
                    TextFormField(
                      controller: _phController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Soil pH Level",
                        hintText: "e.g., 6.8",
                      ),
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          final ph = double.tryParse(value);
                          if (ph == null || ph < 0 || ph > 14) {
                            return "Enter valid pH (0-14)";
                          }
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _nitrogenController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Nitrogen (N) %",
                        hintText: "e.g., 0.15",
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _phosphorusController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Phosphorus (P) ppm",
                        hintText: "e.g., 25",
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _potassiumController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Potassium (K) ppm",
                        hintText: "e.g., 180",
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _organicMatterController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: "Organic Matter %",
                        hintText: "e.g., 2.5",
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _soilType,
                      decoration: const InputDecoration(
                        labelText: "Soil Type",
                      ),
                      items: soilTypes
                          .map((type) => DropdownMenuItem(
                                value: type,
                                child: Text(type.toUpperCase()),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() {
                          _soilType = value!;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: _isLoading ? null : analyzeSoil,
                child: Container(
                  width: double.infinity,
                  height: 52,
                  decoration: BoxDecoration(
                    color: _isLoading ? Colors.grey : const Color(0xFF7B1FA2),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Center(
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "Analyze Soil Health",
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
                const SizedBox(height: 20),
                Container(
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Soil Health Analysis",
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color:
                                  _getStatusColor(_result!['overall_status']),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _result!['overall_status'].toUpperCase(),
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Health Score: ${_result!['soil_health_score']}/100",
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 16),
                      if ((_result!['deficiencies'] as List).isNotEmpty) ...[
                        const Text(
                          "Deficiencies:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.red),
                        ),
                        const SizedBox(height: 8),
                        ...(_result!['deficiencies'] as List)
                            .map((def) => Container(
                                  margin: const EdgeInsets.only(bottom: 4),
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.red.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text("• $def",
                                      style:
                                          const TextStyle(color: Colors.red)),
                                )),
                        const SizedBox(height: 12),
                      ],
                      if ((_result!['excesses'] as List).isNotEmpty) ...[
                        const Text(
                          "Excesses:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange),
                        ),
                        const SizedBox(height: 8),
                        ...(_result!['excesses'] as List).map((exc) =>
                            Container(
                              margin: const EdgeInsets.only(bottom: 4),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.orange.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text("• $exc",
                                  style: const TextStyle(color: Colors.orange)),
                            )),
                        const SizedBox(height: 12),
                      ],
                      const Text(
                        "Recommendations:",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      ...(_result!['recommendations'] as List)
                          .map((rec) => Container(
                                margin: const EdgeInsets.only(bottom: 4),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.blue.shade50,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text("• $rec",
                                    style:
                                        TextStyle(color: Colors.blue.shade800)),
                              )),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSoilCard(String imageName, String label) {
    return Container(
      width: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: DecorationImage(
          image: AssetImage("assets/images/$imageName"),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              Colors.black.withValues(alpha: 0.75),
              Colors.transparent,
            ],
          ),
        ),
        padding: const EdgeInsets.all(8),
        alignment: Alignment.bottomLeft,
        child: Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _phController.dispose();
    _nitrogenController.dispose();
    _phosphorusController.dispose();
    _potassiumController.dispose();
    _organicMatterController.dispose();
    super.dispose();
  }
}
