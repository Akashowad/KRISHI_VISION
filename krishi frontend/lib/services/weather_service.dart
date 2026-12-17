import 'package:flutter/foundation.dart';

import 'api_service.dart';

Future<Map<String, dynamic>> getWeather(double lat, double lon) async {
  try {
    final response = await ApiService().get('/weather/', query: {
      'lat': lat,
      'lon': lon,
    });

    if (response != null && response.statusCode == 200) {
      return response.data;
    }
  } catch (e) {
    if (kDebugMode) {
      debugPrint("Error fetching weather: $e");
    }
  }
  return {};
}
