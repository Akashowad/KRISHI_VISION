import 'package:flutter/material.dart';
import '../../services/api_service.dart';

class MedicineScreen extends StatefulWidget {
  const MedicineScreen({super.key});

  @override
  State<MedicineScreen> createState() => _MedicineScreenState();
}

class _MedicineScreenState extends State<MedicineScreen> {
  Map<String, dynamic> _allDiseases = {};
  List<String> _filteredKeys = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchDiseases();
  }

  Future<void> _fetchDiseases() async {
    try {
      final response = await ApiService().get('/diagnosis/diseases');
      if (response != null && response.statusCode == 200) {
        setState(() {
          _allDiseases = response.data;
          _filteredKeys = _allDiseases.keys.where((k) => k != "Unknown Disease").toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _filterDiseases(String query) {
    setState(() {
      _filteredKeys = _allDiseases.keys
          .where((key) =>
              key.toLowerCase().contains(query.toLowerCase()) &&
              key != "Unknown Disease")
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      appBar: AppBar(
        title: const Text("Plant Medicine"),
        backgroundColor: const Color(0xFF1F8F5F),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            color: const Color(0xFF1F8F5F),
            child: TextField(
              controller: _searchController,
              onChanged: _filterDiseases,
              style: const TextStyle(color: Colors.black),
              decoration: InputDecoration(
                hintText: "Search disease (e.g. Tomato Blight)",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _filteredKeys.length,
                    itemBuilder: (context, index) {
                      final key = _filteredKeys[index];
                      final disease = _allDiseases[key];
                      final displayName = key.replaceAll("___", " ").replaceAll("_", " ");

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ExpansionTile(
                          leading: const Icon(Icons.medical_services, color: Color(0xFF1F8F5F)),
                          title: Text(
                            displayName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "Treatment: ${disease['medicine']}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text("Description:", style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text(disease['description']),
                                  const SizedBox(height: 8),
                                  const Text("Solution:", style: TextStyle(fontWeight: FontWeight.bold)),
                                  Text(disease['solution']),
                                  const SizedBox(height: 8),
                                  const Text("Recommended Medicine:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                                  Text(disease['medicine'], style: const TextStyle(color: Colors.red)),
                                  const SizedBox(height: 8),
                                  const Text("Prevention:", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                                  Text(disease['prevention']),
                                ],
                              ),
                            )
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
