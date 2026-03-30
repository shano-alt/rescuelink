import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});

  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  Position? _currentPosition;
  bool _isLoading = true;
  List<Marker> _markers = [];
  final MapController _mapController = MapController();

  final List<Map<String, dynamic>> _rescueUnits = [
    {
      'id': 'ru1',
      'name': 'BFP Station 1',
      'type': 'Fire',
      'lat': 14.5995,
      'lng': 120.9842,
    },
    {
      'id': 'ru2',
      'name': 'NDRRMC Team Alpha',
      'type': 'Rescue',
      'lat': 14.6010,
      'lng': 120.9820,
    },
    {
      'id': 'ru3',
      'name': 'Red Cross Unit 3',
      'type': 'Medical',
      'lat': 14.5975,
      'lng': 120.9865,
    },
    {
      'id': 'ru4',
      'name': 'PNP Emergency Response',
      'type': 'Police',
      'lat': 14.5980,
      'lng': 120.9800,
    },
  ];

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  Future<void> _initLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _isLoading = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      setState(() {
        _currentPosition = position;
        _isLoading = false;
      });

      _buildMarkers();
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  void _buildMarkers() {
    List<Marker> markers = [];

    if (_currentPosition != null) {
      markers.add(
        Marker(
          width: 40,
          height: 40,
          point: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
          child: const Icon(Icons.person_pin_circle, color: Colors.red, size: 40),
        ),
      );
    }

    for (final unit in _rescueUnits) {
      markers.add(
        Marker(
          width: 40,
          height: 40,
          point: LatLng(unit['lat'], unit['lng']),
          child: const Icon(Icons.local_hospital, color: Colors.blue, size: 32),
        ),
      );
    }

    setState(() => _markers = markers);
  }

  void _centerToUser() {
    if (_currentPosition != null) {
      _mapController.move(
        LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
        15,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final initialTarget = _currentPosition != null
        ? LatLng(_currentPosition!.latitude, _currentPosition!.longitude)
        : const LatLng(14.5995, 120.9842);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rescue Map'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(icon: const Icon(Icons.my_location), onPressed: _centerToUser),
        ],
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : Stack(
                children: [
                  FlutterMap(
                    mapController: _mapController,
                    options: MapOptions(initialCenter: initialTarget, initialZoom: 14),
                    children: [
                      TileLayer(
                        urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                        userAgentPackageName: "com.example.rescuelink",
                      ),
                      MarkerLayer(markers: _markers),
                    ],
                  ),
                  Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: _RescueUnitsLegend(units: _rescueUnits),
                  ),
                ],
              ),
      ),
    );
  }
}

class _RescueUnitsLegend extends StatelessWidget {
  final List<Map<String, dynamic>> units;
  const _RescueUnitsLegend({required this.units});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: theme.cardColor.withOpacity(0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: AppTheme.elevatedShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Nearby Rescue Units', style: theme.textTheme.titleSmall),
          SizedBox(height: 0.5.h),
          ...units.map(
            (unit) => Padding(
              padding: EdgeInsets.symmetric(vertical: 0.3.h),
              child: Row(
                children: [
                  const Icon(Icons.location_on, color: Colors.blue, size: 16),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Text(
                      '${unit['name']} (${unit['type']})',
                      style: theme.textTheme.bodySmall,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}