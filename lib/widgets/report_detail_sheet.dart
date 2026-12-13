import 'dart:io';

import 'package:flutter/material.dart';

import '../models/damage_report.dart';

const Color _primaryBlue = Color(0xFF0755D9);
const Color _darkBlue = Color(0xFF082D64);

Color severityColor(String severity) {
  switch (severity) {
    case 'High':
      return Colors.red.shade600;
    case 'Medium':
      return Colors.orange.shade700;
    default:
      return Colors.green.shade600;
  }
}

String formatDate(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.day}/${d.month}/${d.year}  ${two(d.hour)}:${two(d.minute)}';
}

Widget reportImage(
  String path, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
}) {
  return Image.file(
    File(path),
    width: width,
    height: height,
    fit: fit,
    errorBuilder: (context, error, stackTrace) => Container(
      width: width,
      height: height,
      color: const Color(0xFFEAF0FA),
      child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
    ),
  );
}

Widget severityChip(String severity) {
  final color = severityColor(severity);
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      '$severity severity',
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    ),
  );
}

Widget detailRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 96,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, color: Colors.black54),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: _darkBlue,
            ),
          ),
        ),
      ],
    ),
  );
}

void showReportDetails(BuildContext context, DamageReport report) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: reportImage(report.imagePath, height: 200),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    report.damageType,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: _primaryBlue,
                    ),
                  ),
                ),
                severityChip(report.severity),
              ],
            ),
            const SizedBox(height: 8),
            detailRow('Status', report.status),
            detailRow(
              'Confidence',
              '${(report.confidence * 100).toStringAsFixed(0)}%',
            ),
            detailRow('Reported', formatDate(report.createdAt)),
            detailRow(
              'Location',
              '${report.latitude.toStringAsFixed(5)}, '
                  '${report.longitude.toStringAsFixed(5)}',
            ),
          ],
        ),
      ),
    ),
  );
}