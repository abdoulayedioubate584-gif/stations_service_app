import 'package:cloud_firestore/cloud_firestore.dart';

class Station {
  final String? id;
  final String name;
  final double lat;
  final double lng;
  final String fuel;
  final String hours;
  final String? brand;
  final String? phone;
  final DateTime? createdAt;
  // --- NOUVEAU CHAMP ---
  final bool? isAvailable;
  final Map<String, bool>? availableFuels;

  const Station({
    this.id,
    required this.name,
    required this.lat,
    required this.lng,
    required this.fuel,
    required this.hours,
    this.brand,
    this.phone,
    this.createdAt,
    this.isAvailable, // Optionnel au début
    this.availableFuels,
  });

  bool get hasEssence => availableFuels?['essence'] ?? false;
  bool get hasGasoil => availableFuels?['gasoil'] ?? false;
  bool get hasGaz => availableFuels?['gaz'] ?? false;

  bool get isClosed {
    if (availableFuels != null) {
      return !(hasEssence || hasGasoil || hasGaz);
    }
    return !(isAvailable ?? false);
  }

  static Map<String, bool> _inferAvailableFuels({
    required String fuelLabel,
    required bool baseAvailability,
  }) {
    final raw = fuelLabel.toLowerCase();
    bool mentionsEssence = raw.contains('essence');
    bool mentionsGasoil = raw.contains('gasoil') || raw.contains('gazole');
    bool mentionsGaz = raw.contains('gaz');

    if (!mentionsEssence && !mentionsGasoil && !mentionsGaz) {
      mentionsEssence = true;
      mentionsGasoil = true;
    }

    return {
      'essence': baseAvailability && mentionsEssence,
      'gasoil': baseAvailability && mentionsGasoil,
      'gaz': baseAvailability && mentionsGaz,
    };
  }

  /// Crée une copie modifiée de la station
  Station copyWith({
    String? id,
    String? name,
    double? lat,
    double? lng,
    String? fuel,
    String? hours,
    String? brand,
    String? phone,
    DateTime? createdAt,
    bool? isAvailable,
    Map<String, bool>? availableFuels,
  }) {
    return Station(
      id: id ?? this.id,
      name: name ?? this.name,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      fuel: fuel ?? this.fuel,
      hours: hours ?? this.hours,
      brand: brand ?? this.brand,
      phone: phone ?? this.phone,
      createdAt: createdAt ?? this.createdAt,
      isAvailable: isAvailable ?? this.isAvailable,
      availableFuels: availableFuels ?? this.availableFuels,
    );
  }

  /// Convertit une station depuis JSON
  factory Station.fromJson(Map<String, dynamic> json) {
    final bool baseAvailability =
        (json['isAvailable'] as bool?) ?? (json['hasFuel'] as bool?) ?? false;

    final rawAvailableFuels = json['availableFuels'];
    Map<String, bool>? parsedAvailableFuels;
    if (rawAvailableFuels is Map) {
      parsedAvailableFuels = rawAvailableFuels.map(
        (k, v) => MapEntry(k.toString(), v == true),
      );
    }

    final String fuelLabel = json['fuel'] as String;

    return Station(
      id: json['id'] as String?,
      name: json['name'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      fuel: fuelLabel,
      hours: json['hours'] as String,
      brand: json['brand'] as String?,
      phone: json['phone'] as String?,
      isAvailable: baseAvailability,
      availableFuels: parsedAvailableFuels ??
          _inferAvailableFuels(
            fuelLabel: fuelLabel,
            baseAvailability: baseAvailability,
          ),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  /// Convertit une station depuis un document Firestore
  factory Station.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final bool baseAvailability =
        (data['isAvailable'] as bool?) ?? (data['hasFuel'] as bool?) ?? false;

    final rawAvailableFuels = data['availableFuels'];
    Map<String, bool>? parsedAvailableFuels;
    if (rawAvailableFuels is Map) {
      parsedAvailableFuels = rawAvailableFuels.map(
        (k, v) => MapEntry(k.toString(), v == true),
      );
    }

    final String fuelLabel = data['fuel'] as String;

    return Station(
      id: doc.id,
      name: data['name'] as String,
      lat: (data['lat'] as num).toDouble(),
      lng: (data['lng'] as num).toDouble(),
      fuel: fuelLabel,
      hours: data['hours'] as String,
      brand: data['brand'] as String?,
      phone: data['phone'] as String?,
      isAvailable: baseAvailability,
      availableFuels: parsedAvailableFuels ??
          _inferAvailableFuels(
            fuelLabel: fuelLabel,
            baseAvailability: baseAvailability,
          ),
      createdAt: data['createdAt'] != null
          ? (data['createdAt'] as Timestamp).toDate()
          : null,
    );
  }

  /// Convertit une station en JSON
  Map<String, dynamic> toJson() {
    final bool computedAvailable =
        availableFuels != null ? !(isClosed) : (isAvailable ?? false);

    return {
      'id': id,
      'name': name,
      'lat': lat,
      'lng': lng,
      'fuel': fuel,
      'hours': hours,
      'brand': brand,
      'phone': phone,
      'isAvailable': computedAvailable,
      'availableFuels': availableFuels,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Station &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          name == other.name &&
          phone == other.phone &&
          isAvailable == other.isAvailable &&
          availableFuels == other.availableFuels;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      phone.hashCode ^
      isAvailable.hashCode ^
      availableFuels.hashCode;
}
