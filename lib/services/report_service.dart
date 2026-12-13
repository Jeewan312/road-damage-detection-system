import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/damage_report.dart';

/// Stores reports on the phone. Screens listen to [reports] and update
/// automatically whenever a report is added or deleted.
class ReportService {
  static const String _key = 'damage_reports';

  static final ValueNotifier<List<DamageReport>> reports =
      ValueNotifier<List<DamageReport>>(const []);

  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];

    final list = <DamageReport>[];
    for (final item in raw) {
      try {
        list.add(
          DamageReport.fromJson(jsonDecode(item) as Map<String, dynamic>),
        );
      } catch (_) {
        // Skip any corrupted entry.
      }
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    reports.value = list;
    _loaded = true;
  }

  static Future<void> _persist(List<DamageReport> list) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      list.map((r) => jsonEncode(r.toJson())).toList(),
    );
  }

  static Future<void> add(DamageReport report) async {
    final list = [report, ...reports.value];
    reports.value = list;
    await _persist(list);
  }

  static Future<void> delete(String id) async {
    final target = reports.value.where((r) => r.id == id).toList();
    final list = reports.value.where((r) => r.id != id).toList();
    reports.value = list;
    await _persist(list);

    for (final r in target) {
      try {
        final file = File(r.imagePath);
        if (await file.exists()) await file.delete();
      } catch (_) {}
    }
  }
}