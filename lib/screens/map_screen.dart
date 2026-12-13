import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/damage_report.dart';
import '../services/report_service.dart';
import '../widgets/report_detail_sheet.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  static const LatLng _kathmanduCenter = LatLng(27.7172, 85.3240);
  static const String _osmTileUrl =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String _packageName = 'np.roadfix.app';

  final MapController _mapController = MapController();

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<DamageReport>>(
      valueListenable: ReportService.reports,
      builder: (context, reports, _) {
        return Stack(
          children: [
            FlutterMap(
              mapController: _mapController,
              options: const MapOptions(
                initialCenter: _kathmanduCenter,
                initialZoom: 13.5,
              ),
              children: [
                TileLayer(
                  urlTemplate: _osmTileUrl,
                  userAgentPackageName: _packageName,
                ),
                MarkerLayer(
                  markers: reports.map(_buildMarker).toList(),
                ),
              ],
            ),
            if (reports.isNotEmpty)
              Positioned(
                right: 14,
                bottom: 14,
                child: FloatingActionButton.small(
                  heroTag: 'latest_report_fab',
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF0755D9),
                  tooltip: 'Go to latest report',
                  onPressed: () {
                    final latest = reports.first;
                    _mapController.move(
                      LatLng(latest.latitude, latest.longitude),
                      16,
                    );
                  },
                  child: const Icon(Icons.my_location_rounded),
                ),
              ),
          ],
        );
      },
    );
  }

  Marker _buildMarker(DamageReport report) {
    return Marker(
      point: LatLng(report.latitude, report.longitude),
      width: 44,
      height: 44,
      child: GestureDetector(
        onTap: () => showReportDetails(context, report),
        child: Icon(
          Icons.location_pin,
          color: severityColor(report.severity),
          size: 40,
        ),
      ),
    );
  }
}