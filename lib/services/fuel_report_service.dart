import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/fuel_report_entry.dart';

class FuelReportService {
  static const String _key = 'fuel_reports_v1';
  static const int _maxEntries = 200;

  static Future<List<FuelReportEntry>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const [];

    final decoded = json.decode(raw);
    if (decoded is! List) return const [];

    final entries = <FuelReportEntry>[];
    for (final item in decoded) {
      if (item is Map) {
        entries.add(FuelReportEntry.fromJson(Map<String, dynamic>.from(item)));
      }
    }

    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  static Future<void> add(FuelReportEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getAll();
    final updated = <FuelReportEntry>[entry, ...current];
    final trimmed = updated.take(_maxEntries).toList();

    await prefs.setString(
      _key,
      json.encode(trimmed.map((e) => e.toJson()).toList()),
    );
  }

  static Future<Map<String, FuelReportEntry>> getLatestByFuelForStation(
      String stationId) async {
    final entries = await getAll();
    final latest = <String, FuelReportEntry>{};
    for (final e in entries) {
      if (e.stationId != stationId) continue;
      if (!latest.containsKey(e.fuelType)) {
        latest[e.fuelType] = e;
      }
      if (latest.length == 3) break;
    }
    return latest;
  }
}
