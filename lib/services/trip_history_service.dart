import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/trip_history_entry.dart';

class TripHistoryService {
  static const String _key = 'trip_history_entries_v1';
  static const int _maxEntries = 50;

  static Future<List<TripHistoryEntry>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return const [];

    final decoded = json.decode(raw);
    if (decoded is! List) return const [];

    final entries = <TripHistoryEntry>[];
    for (final item in decoded) {
      if (item is Map) {
        entries.add(
          TripHistoryEntry.fromJson(Map<String, dynamic>.from(item)),
        );
      }
    }

    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  static Future<void> add(TripHistoryEntry entry) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getAll();

    final withoutSame = current
        .where(
          (e) =>
              !(e.destinationLat == entry.destinationLat &&
                  e.destinationLng == entry.destinationLng &&
                  e.stationName == entry.stationName),
        )
        .toList();

    final updated = <TripHistoryEntry>[entry, ...withoutSame];
    final trimmed = updated.take(_maxEntries).toList();

    await prefs.setString(
      _key,
      json.encode(trimmed.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> removeById(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getAll();
    final updated = current.where((e) => e.id != id).toList();
    await prefs.setString(
      _key,
      json.encode(updated.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
