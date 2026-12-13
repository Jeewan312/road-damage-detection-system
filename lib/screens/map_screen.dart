import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const kathmandu = LatLng(27.7172, 85.3240);

    return Scaffold(
      appBar: AppBar(title: const Text('RoadFix Map')),
      body: FlutterMap(
        options: const MapOptions(
          initialCenter: kathmandu,
          initialZoom: 13.5,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.road_detection_system',
          ),
          const MarkerLayer(
            markers: [
              Marker(
                point: kathmandu,
                width: 44,
                height: 44,
                child: Icon(
                  Icons.location_pin,
                  color: Colors.red,
                  size: 40,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}