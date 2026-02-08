import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/fuel_report_entry.dart';
import '../services/fuel_report_service.dart';

final latestFuelReportsForStationProvider =
    FutureProvider.family<Map<String, FuelReportEntry>, String>((ref, stationId) {
  return FuelReportService.getLatestByFuelForStation(stationId);
});
