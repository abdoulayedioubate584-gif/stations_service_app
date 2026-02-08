import 'package:flutter/foundation.dart';

@immutable
class FuelReportEntry {
  final String id;
  final String stationId;
  final String stationName;
  final String fuelType; // essence | gasoil | gaz
  final bool available;
  final DateTime createdAt;

  const FuelReportEntry({
    required this.id,
    required this.stationId,
    required this.stationName,
    required this.fuelType,
    required this.available,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stationId': stationId,
      'stationName': stationName,
      'fuelType': fuelType,
      'available': available,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FuelReportEntry.fromJson(Map<String, dynamic> json) {
    return FuelReportEntry(
      id: (json['id'] ?? '').toString(),
      stationId: (json['stationId'] ?? '').toString(),
      stationName: (json['stationName'] ?? '').toString(),
      fuelType: (json['fuelType'] ?? '').toString(),
      available: json['available'] == true,
      createdAt: DateTime.parse((json['createdAt'] ?? '').toString()),
    );
  }
}
