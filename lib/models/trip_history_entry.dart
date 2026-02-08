import 'package:flutter/foundation.dart';

@immutable
class TripHistoryEntry {
  final String id;
  final String? stationId;
  final String stationName;
  final double destinationLat;
  final double destinationLng;
  final double? originLat;
  final double? originLng;
  final DateTime createdAt;

  const TripHistoryEntry({
    required this.id,
    required this.stationName,
    required this.destinationLat,
    required this.destinationLng,
    required this.createdAt,
    this.stationId,
    this.originLat,
    this.originLng,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'stationId': stationId,
      'stationName': stationName,
      'destinationLat': destinationLat,
      'destinationLng': destinationLng,
      'originLat': originLat,
      'originLng': originLng,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory TripHistoryEntry.fromJson(Map<String, dynamic> json) {
    return TripHistoryEntry(
      id: (json['id'] ?? '').toString(),
      stationId: (json['stationId'] as String?),
      stationName: (json['stationName'] ?? '').toString(),
      destinationLat: (json['destinationLat'] as num).toDouble(),
      destinationLng: (json['destinationLng'] as num).toDouble(),
      originLat: (json['originLat'] as num?)?.toDouble(),
      originLng: (json['originLng'] as num?)?.toDouble(),
      createdAt: DateTime.parse((json['createdAt'] ?? '').toString()),
    );
  }
}
