import 'dart:convert';
import 'package:http/http.dart' as http;

/// 🌋 DisasterService handles fetching earthquake data from PHIVOLCS
/// and formatting it to work with your UI.
class DisasterService {

  /// Fetch latest earthquakes from PHIVOLCS API
  /// Returns a List<Map<String, dynamic>> ready for the UI
  static Future<List<Map<String, dynamic>>> fetchEarthquakes() async {
    final url = Uri.parse(
        "https://earthquake.phivolcs.dost.gov.ph/api/earthquake/latest");

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        final List quakes = data['features'] ?? [];

        return quakes.map<Map<String, dynamic>>((q) {
          final props = q['properties'];
          final coords = q['geometry']['coordinates'];

          return {
            // Generate unique ID using timestamp
            "id": DateTime.now().microsecondsSinceEpoch.toString(),
            "type": "Earthquake",
            "description": "M${props['mag']} - ${props['place']}",
            "severity": _getSeverity(props['mag']),
            "lat": coords[1],
            "lng": coords[0],
            "location": {
                "latitude": coords[1], "longitude": coords[0]},
          };
        }).toList();
      } else {
        throw Exception(
            "Failed to load earthquake data (status ${response.statusCode})");
      }
    } catch (e) {
      // Optional: fallback to empty list if API fails
      print("DisasterService API Error: $e");
      return [];
    }
  }

  /// Convert magnitude to severity: high / medium / low
  static String _getSeverity(dynamic mag) {
    double m = 0.0;
    try {
      m = mag.toDouble();
    } catch (_) {}

    if (m >= 5) return "high";
    if (m >= 3) return "medium";
    return "low";
  }
}