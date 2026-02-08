import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/trip_history_entry.dart';
import '../services/trip_history_service.dart';

class TripHistoryNotifier extends AsyncNotifier<List<TripHistoryEntry>> {
  Future<List<TripHistoryEntry>> _load() async {
    return TripHistoryService.getAll();
  }

  @override
  Future<List<TripHistoryEntry>> build() async {
    return _load();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_load);
  }

  Future<void> add(TripHistoryEntry entry) async {
    await TripHistoryService.add(entry);
    await refresh();
  }

  Future<void> removeById(String id) async {
    await TripHistoryService.removeById(id);
    await refresh();
  }

  Future<void> clear() async {
    await TripHistoryService.clear();
    await refresh();
  }
}

final tripHistoryProvider =
    AsyncNotifierProvider<TripHistoryNotifier, List<TripHistoryEntry>>(
  TripHistoryNotifier.new,
);
