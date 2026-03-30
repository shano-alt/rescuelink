import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/app_export.dart';
import './widgets/active_incident_widget.dart';
import './widgets/disaster_status_widget.dart';
import './widgets/quick_access_grid_widget.dart';
import './widgets/sos_button_widget.dart';
import '../../services/disaster_service.dart';

import 'dart:convert';
import 'package:http/http.dart' as http;

class DisasterService {
  static Future<List<Map<String, dynamic>>> fetchEarthquakes() async {
    final url = Uri.parse(
      'https://earthquake.usgs.gov/earthquakes/feed/v1.0/summary/all_hour.geojson',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);

      final List features = data['features'];

      return features.map((e) {
        final coords = e['geometry']['coordinates'];

        return {
          "id": e['id'],
          "type": "earthquake",
          "lat": coords[1],
          "lng": coords[0],
          "magnitude": e['properties']['mag'],
          "place": e['properties']['place'],
        };
      }).toList();
    } else {
      throw Exception("Failed to load earthquakes");
    }
  }
}

class HomePageInitialPage extends StatefulWidget {
  const HomePageInitialPage({super.key});

  @override
  State<HomePageInitialPage> createState() => _HomePageInitialPageState();
}

class _HomePageInitialPageState extends State<HomePageInitialPage> {
  Position? userPosition;
  String lastUpdated = "Loading...";
  List<Map<String, dynamic>> apiDisasters = [];

  @override
  void initState() {
    super.initState();
    _initialize();
    _initRealtime();
    _startAutoFetch();
    
  }

  // ================= INIT =================
  Future<void> _initialize() async {
    await _getLocation();
    await _fetchApiData();
    _updateTime();
  }

  Future<void> _initRealtime() async {
  await _getLocation();
}

  void _startAutoFetch() {
  Future.doWhile(() async {
    await _fetchApiData();
    await Future.delayed(const Duration(seconds: 10));
    return true;
  });
}

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      lastUpdated = "${now.hour}:${now.minute.toString().padLeft(2, '0')}";
    });
  }

  // ================= LOCATION =================
  Future<void> _getLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showSnack("Enable location services");
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        _showSnack("Location permission denied permanently");
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() => userPosition = pos);
    } catch (e) {
      _showSnack("Failed to get location");
    }
  }

  // ================= API =================
  Future<void> _fetchApiData() async {
  try {
    final quakes = await DisasterService.fetchEarthquakes();

    setState(() {
      apiDisasters = quakes.map((d) {
  return {
    "id": "api_${d['lat']}_${d['lng']}", // ✅ UNIQUE ID
    ...d,
    "status": "Active",
    "location": {
      "latitude": d['lat'],
      "longitude": d['lng'],
    }
  };
}).toList();
    });

    
    print("🌐 API COUNT: ${apiDisasters.length}");

  } catch (e) {
    print("API ERROR: $e");
  }
}

  // ================= FILTER =================
  List<Map<String, dynamic>> _filterNearby(List<Map<String, dynamic>> disasters) {
  if (userPosition == null) return [];

  return disasters.where((d) {
    final loc = d['location'];

    double? lat;
    double? lng;

    // ✅ FIRESTORE (GeoPoint)
    if (loc is GeoPoint) {
      lat = loc.latitude;
      lng = loc.longitude;
    }

    // ✅ API (Map)
    else if (loc is Map<String, dynamic>) {
      lat = loc['latitude'];
      lng = loc['longitude'];
    }

    if (lat == null || lng == null) return false;

    final distance = Geolocator.distanceBetween(
      userPosition!.latitude,
      userPosition!.longitude,
      lat,
      lng,
    );

    print("📍 Distance: $distance");

    return distance <= 10000; // 10km
  }).toList();
}

  // ================= UTIL =================
  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _onRefresh() async {
    HapticFeedback.mediumImpact();
    await _fetchApiData();
    _updateTime();
  }

  void _onSOSLongPress(String type) {
    HapticFeedback.heavyImpact();
    Navigator.pushNamed(
      context,
      '/sos-page',
      arguments: {"type": type},
    );
  }

  // ================= BUILD =================
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
          child: RefreshIndicator(
            onRefresh: _onRefresh,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(child: _buildHeader(theme)),
                SliverToBoxAdapter(child: SizedBox(height: 2.h)),

                // SOS BUTTON
                SliverToBoxAdapter(
                  child: SOSButtonWidget(
                    onTap: () => Navigator.pushNamed(context, '/sos-page'),
                    onLongPress: _onSOSLongPress,
                  ),
                ),

                SliverToBoxAdapter(child: SizedBox(height: 2.h)),

                // DISASTER STATUS
                SliverToBoxAdapter(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('disasters')
                        .where('status', isEqualTo: 'Active')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }


                      final firestoreData = snapshot.data!.docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        data['id'] = doc.id;
                        return data;
                      }).toList();

                      // Merge + remove duplicates
                      final merged = {
                        for (var d in [...firestoreData, ...apiDisasters])
                          d['id']: d
                      }.values.toList();

                      final nearby = _filterNearby(merged);

                      if (nearby.isEmpty) {
                        return DisasterStatusWidget(
                          lastUpdated: "No nearby active disasters.",
                          disasters: [],
                          userPosition: userPosition,
                        );
                      }

                      return DisasterStatusWidget(
                        lastUpdated:
                            "Updated $lastUpdated • ${nearby.length} nearby",
                        disasters: nearby,
                        userPosition: userPosition,
                      );
                    },
                  ),
                ),

                SliverToBoxAdapter(child: SizedBox(height: 2.h)),

                // QUICK ACCESS
                SliverToBoxAdapter(
                  child: QuickAccessGridWidget(
                    onEvacuationTap: () =>
                        Navigator.pushNamed(context, '/map-page'),
                    onHotlineTap: () {},
                  ),
                ),

                SliverToBoxAdapter(child: SizedBox(height: 2.h)),

                // INCIDENT LIST
                SliverToBoxAdapter(
                  child: StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('disasters')
                        .where('status', isEqualTo: 'Active')
                        .snapshots(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      final disasters = snapshot.data!.docs.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        data['id'] = doc.id;
                        return data;
                      }).toList();

                      if (disasters.isEmpty) {
                        return const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text("No active incidents."),
                        );
                      }

                      return Column(
                        children: disasters.map((d) {
                          return ActiveIncidentWidget();
                        }).toList(),
                      );
                    },
                  ),
                ),

                SliverToBoxAdapter(child: SizedBox(height: 2.h)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ================= HEADER =================
  Widget _buildHeader(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Emergency Hub',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: AppTheme.primaryEmergency,
              ),
            ),
            Text("Last updated: $lastUpdated"),
          ],
        ),
        GestureDetector(
          onTap: () =>
              Navigator.pushNamed(context, '/notifications-page'),
          child: const Icon(Icons.notifications),
        ),
      ],
    );
  }
}