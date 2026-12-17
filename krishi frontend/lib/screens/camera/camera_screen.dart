import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../diagnosis/diagnosis_result_screen.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  Uint8List? _selectedImageBytes;
  String? _selectedImageName;
  final ImagePicker _picker = ImagePicker();

  Future<void> pickFromGallery() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageName = picked.name;
      });
    }
  }

  Future<void> pickFromCamera() async {
    final picked = await _picker.pickImage(source: ImageSource.camera);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
        _selectedImageName = picked.name;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background / Preview
          Positioned.fill(
            child: _selectedImageBytes != null
                ? Image.memory(
                    _selectedImageBytes!,
                    fit: BoxFit.cover,
                  )
                : Container(
                    color: Colors.black,
                    child: Center(
                      child: Icon(
                        Icons.camera_alt_outlined,
                        color: Colors.grey.shade800,
                        size: 80,
                      ),
                    ),
                  ),
          ),

          // Dark Overlay (only if image is selected, for better text visibility)
          if (_selectedImageBytes != null)
            Positioned.fill(
              child: Container(color: Colors.black.withValues(alpha: 0.35)),
            ),

          // Top Bar
          Positioned(
            top: 40,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                CircleAvatar(
                  backgroundColor: Colors.black45,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2FBF71),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.circle, size: 10, color: Colors.white),
                      SizedBox(width: 6),
                      Text(
                        "AI ANALYSIS ACTIVE",
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const CircleAvatar(
                  backgroundColor: Colors.black45,
                  child: Icon(Icons.flash_on, color: Colors.white),
                ),
              ],
            ),
          ),

          // Center Guide (Only show when NO image is selected)
          if (_selectedImageBytes == null)
            const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "Position the leaf inside the frame",
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                  SizedBox(height: 20),
                  // Visual Frame Guide can be added here
                  Icon(Icons.crop_free, color: Colors.white54, size: 250),
                ],
              ),
            ),

          // Bottom Controls
          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Column(
              children: [
                // Analyze Button (Visible ONLY if image is selected)
                // Analyze Button (ONLY when image is selected)
                if (_selectedImageBytes != null)
                  InkWell(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DiagnosisResultScreen(),
                          settings: RouteSettings(
                            arguments: {
                              "bytes": _selectedImageBytes,
                              "name": _selectedImageName,
                            },
                          ),
                        ),
                      );
                    },
                    child: Container(
                      height: 50,
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E),
                        borderRadius: BorderRadius.circular(25),
                      ),
                      child: const Center(
                        child: Text(
                          "Analyze Leaf",
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),

                // Control Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Gallery Button
                    Column(
                      children: [
                        GestureDetector(
                          onTap: pickFromGallery,
                          child: const CircleAvatar(
                            radius: 26,
                            backgroundColor: Colors.black45,
                            child: Icon(Icons.image,
                                color: Colors.white, size: 26),
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text("Gallery",
                            style: TextStyle(color: Colors.white)),
                      ],
                    ),

                    // Camera/Retake Button
                    GestureDetector(
                      onTap: pickFromCamera,
                      child: Container(
                        height: 70,
                        width: 70,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _selectedImageBytes != null
                              ? Colors.white
                              : Colors.white,
                          // If image selected, maybe show 'Retake' style or same camera icon
                          border: Border.all(
                              color: const Color(0xFF2FBF71), width: 5),
                        ),
                        child: Icon(
                            _selectedImageBytes != null
                                ? Icons.refresh
                                : Icons.camera_alt,
                            size: 30,
                            color: const Color(0xFF2FBF71)),
                      ),
                    ),

                    // Help Button
                    const Column(
                      children: [
                        CircleAvatar(
                          radius: 26,
                          backgroundColor: Colors.black45,
                          child: Icon(Icons.help_outline, color: Colors.white),
                        ),
                        SizedBox(height: 6),
                        Text("Help", style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ],
                ),

                // Retake label if image selected
                if (_selectedImageBytes != null)
                  const Padding(
                    padding: EdgeInsets.only(top: 8.0),
                    child: Text("Retake",
                        style: TextStyle(color: Colors.white, fontSize: 12)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
