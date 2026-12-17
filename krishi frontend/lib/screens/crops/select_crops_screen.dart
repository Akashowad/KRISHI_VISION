import 'package:flutter/material.dart';
import '../../services/api_service.dart';


class SelectCropsScreen extends StatefulWidget {
  const SelectCropsScreen({super.key});

  @override
  State<SelectCropsScreen> createState() => _SelectCropsScreenState();
}

class _SelectCropsScreenState extends State<SelectCropsScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _userCrops = [];

  final List<Map<String, dynamic>> crops = [
    {"name": "Tomato", "image": "assets/images/tomato.png", "selected": false},
    {"name": "Banana", "image": "assets/images/banana.png", "selected": false},
    {"name": "Wheat", "image": "assets/images/wheat.png", "selected": false},
    {"name": "Cotton", "image": "assets/images/cotton.png", "selected": false},
    {"name": "Brinjal", "image": "assets/images/brinjal.png", "selected": false},
    {"name": "Chilli", "image": "assets/images/chilli.png", "selected": false},
    {"name": "Rice", "image": "assets/images/rice.png", "selected": false},
    {"name": "Maize", "image": "assets/images/maize.png", "selected": false},
    {"name": "Potato", "image": "assets/images/potato.png", "selected": false},
  ];

  @override
  void initState() {
    super.initState();
    _fetchUserCrops();
  }

  Future<void> _fetchUserCrops() async {
    try {
      final response = await ApiService().getCrops();
      if (response != null && response.statusCode == 200) {
        final List fetched = response.data;
        setState(() {
          _userCrops = List<Map<String, dynamic>>.from(fetched);
          // Update selection state
          for (var crop in crops) {
            crop["selected"] = _userCrops.any((uc) => uc["name"] == crop["name"]);
          }
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _saveSelection() async {
    setState(() => _isLoading = true);
    try {
      final selectedCrops = crops.where((c) => c["selected"] == true).toList();
      
      // For each newly selected crop, add it if not already present
      for (var crop in selectedCrops) {
        if (!_userCrops.any((uc) => uc["name"] == crop["name"])) {
          await ApiService().addCrop({
            "name": crop["name"],
            "area": 0.0, // Placeholder
            "planting_date": DateTime.now().toIso8601String(),
          });
        }
      }

      // For each unselected crop that was previously present, delete it
      final unselectedCrops = crops.where((c) => c["selected"] == false).toList();
      for (var crop in unselectedCrops) {
        final existing = _userCrops.firstWhere((uc) => uc["name"] == crop["name"], orElse: () => {});
        if (existing.isNotEmpty) {
          await ApiService().deleteCrop(existing["id"]);
        }
      }

      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error saving: $e")),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  int get selectedCount =>
      crops.where((element) => element["selected"] == true).length;

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Select Your Crops",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Progress Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "CURRENT SELECTION",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "$selectedCount of ${crops.length} selected",
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: selectedCount / crops.length,
                    backgroundColor: Colors.grey.shade200,
                    color: Colors.green,
                    minHeight: 6,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Search Bar
            TextField(
              decoration: InputDecoration(
                hintText: "Search your crops...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Crop Grid
            Expanded(
              child: GridView.builder(
                itemCount: crops.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 18,
                  crossAxisSpacing: 18,
                ),
                itemBuilder: (context, index) {
                  final crop = crops[index];
                  final bool selected = crop["selected"];

                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        crop["selected"] = !selected;
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(
                            alignment: Alignment.topRight,
                            children: [
                              Container(
                                width: 110,
                                height: 110,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: selected
                                        ? Colors.green
                                        : Colors.grey.shade300,
                                    width: 4,
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: ClipOval(
                                    child: Image.asset(
                                      crop["image"],
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) => 
                                        const Icon(Icons.eco, size: 50, color: Colors.green),
                                    ),
                                  ),
                                ),
                              ),
                              if (selected)
                                const Positioned(
                                  right: 6,
                                  top: 6,
                                  child: CircleAvatar(
                                    radius: 12,
                                    backgroundColor: Colors.green,
                                    child: Icon(Icons.check,
                                        size: 14, color: Colors.white),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            crop["name"],
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 12),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: _saveSelection,
                child: const Text(
                  "Save Selection →",
                  style: TextStyle(fontSize: 16, color: Colors.white),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Request Crop Button
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.add, color: Colors.green),
              label: const Text(
                "Request New Crop",
                style: TextStyle(color: Colors.green),
              ),
              style: OutlinedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                side: const BorderSide(color: Colors.green),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
