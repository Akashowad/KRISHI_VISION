import 'dart:typed_data';

import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class DiagnosisResultScreen extends StatefulWidget {
  const DiagnosisResultScreen({super.key});

  @override
  State<DiagnosisResultScreen> createState() => _DiagnosisResultScreenState();
}

class _DiagnosisResultScreenState extends State<DiagnosisResultScreen> {
  bool _isLoading = true;
  Map<String, dynamic>? _diagnosisResult;
  String? _errorMessage;
  bool _startedDiagnosis = false;

  IconData _getPlantIcon(String plantType) {
    switch (plantType.toLowerCase()) {
      case 'tomato':
        return Icons.local_florist;
      case 'banana':
        return Icons.grass;
      case 'apple':
        return Icons.apple;
      case 'grape':
        return Icons.wine_bar;
      case 'potato':
        return Icons.restaurant;
      case 'corn':
        return Icons.grain;
      case 'pepper':
        return Icons.spa;
      case 'orange':
        return Icons.emoji_food_beverage;
      case 'peach':
        return Icons.emoji_food_beverage;
      case 'cherry':
        return Icons.celebration;
      case 'blueberry':
        return Icons.blur_circular;
      case 'strawberry':
        return Icons.celebration;
      case 'raspberry':
        return Icons.circle;
      case 'soybean':
        return Icons.eco;
      case 'squash':
        return Icons.spa;
      default:
        return Icons.nature;
    }
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_startedDiagnosis) {
      _startedDiagnosis = true;
      _performDiagnosis();
    }
  }

  Future<void> _performDiagnosis() async {
    final args = ModalRoute.of(context)?.settings.arguments;
    final imageBytes = args is Map<String, dynamic>
        ? args["bytes"] as Uint8List?
        : args as Uint8List?;
    final imageName = args is Map<String, dynamic>
        ? args["name"]?.toString() ?? "crop.jpg"
        : "crop.jpg";

    if (imageBytes == null) {
      setState(() {
        _errorMessage = "No image provided";
        _isLoading = false;
      });
      return;
    }

    try {
      final response =
          await ApiService().diagnoseCropBytes(imageBytes, filename: imageName);

      if (response != null && response.statusCode == 200) {
        setState(() {
          _diagnosisResult = response.data;
          _isLoading = false;
        });
      } else {
        setState(() {
          _errorMessage = "Failed to diagnose image";
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Error: ${e.toString()}";
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final imageBytes = args is Map<String, dynamic>
        ? args["bytes"] as Uint8List?
        : args as Uint8List?;
    final confidence = (_diagnosisResult?["confidence"] as num?) ?? 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF7FBF8),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Diagnosis Result",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor:
                        AlwaysStoppedAnimation<Color>(Color(0xFF2FBF71)),
                  ),
                  SizedBox(height: 16),
                  Text(
                    "Analyzing leaf...",
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          : _errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.red,
                          size: 64,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _errorMessage!,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.red,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2FBF71),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          onPressed: _performDiagnosis,
                          child: const Text(
                            "Try Again",
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Selected Leaf Image
                      Container(
                        height: 220,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          color: Colors.grey.shade200,
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: imageBytes != null
                              ? Image.memory(imageBytes, fit: BoxFit.cover)
                              : Image.asset(
                                  "assets/images/leaf.jpg",
                                  fit: BoxFit.cover,
                                ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Result Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Disease Detected",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Icon(
                                  _getPlantIcon(
                                      _diagnosisResult?["plant_type"] ??
                                          "Unknown"),
                                  color: const Color(0xFF2FBF71),
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _diagnosisResult?["plant_type"] ??
                                            "Unknown Plant",
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey,
                                        ),
                                      ),
                                      Text(
                                        _diagnosisResult?["disease"] ??
                                            "Unknown Disease",
                                        style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF2FBF71),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                const Icon(Icons.check_circle,
                                    color: Color(0xFF2FBF71), size: 18),
                                const SizedBox(width: 6),
                                Text(
                                  "Confidence: ${(confidence * 100).toStringAsFixed(1)}%",
                                  style:
                                      const TextStyle(color: Color(0xFF2FBF71)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Description Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Description",
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _diagnosisResult?["description"] ??
                                  "No description available",
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Solution Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              "Recommended Solution",
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _diagnosisResult?["solution"] ??
                                  "No solution available",
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Medicine Card
                      if (_diagnosisResult?["medicine"] != null &&
                          _diagnosisResult!["medicine"].isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Recommended Medicine",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _diagnosisResult!["medicine"],
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 20),

                      // Prevention Card
                      if (_diagnosisResult?["prevention"] != null &&
                          _diagnosisResult!["prevention"].isNotEmpty)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Prevention Tips",
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _diagnosisResult!["prevention"],
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 30),

                      // Bottom Button
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2FBF71),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: const Text(
                            "Back to Camera",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),
                    ],
                  ),
                ),
    );
  }
}
