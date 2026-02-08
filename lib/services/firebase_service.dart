import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service d'authentification en mode DÉMO UNIQUEMENT
class FirebaseAuthService {
  static const _mockUsersKey = 'mock_auth_users';
  static const _currentUserKey = 'mock_current_user';
  static const _mockUsersMetaKey = 'mock_auth_users_meta';

  /// Toujours retourner false pour forcer le mode démo
  static bool isConfigured() {
    return false; // FORCÉ EN MODE DÉMO
  }

  /// Créer un compte utilisateur (MODE DÉMO)
  static Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
    String role = 'user',
  }) async {
    try {
      debugPrint('📝 Inscription mode démo: $email (rôle: $role)');

      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_mockUsersKey) ?? '{}';
      final Map<String, dynamic> users = json.decode(raw);

      // Vérifier si l'utilisateur existe déjà
      if (users.containsKey(email)) {
        throw Exception('Cet email est déjà utilisé.');
      }

      // Créer le compte
      users[email] = json.encode({
        'password': password,
        'displayName': displayName,
        'role': role,
        'createdAt': DateTime.now().toIso8601String(),
      });

      await prefs.setString(_mockUsersKey, json.encode(users));

      // Connecter automatiquement
      await prefs.setString(_currentUserKey, email);
      await prefs.setString('demo_user_role', role);
      await prefs.setString('demo_user_email', email);

      debugPrint('✅ Inscription réussie: $email');

      // Créer une station si c'est un compte station
      if (role == 'station') {
        await _createMockStation(email, displayName);
      }
    } catch (e) {
      debugPrint('❌ Erreur inscription: $e');
      rethrow;
    }
  }

  /// Connexion utilisateur (MODE DÉMO)
  static Future<void> signIn({
    required String email,
    required String password,
  }) async {
    try {
      debugPrint('🔑 Connexion mode démo: $email');

      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_mockUsersKey) ?? '{}';
      final Map<String, dynamic> users = json.decode(raw);

      if (!users.containsKey(email)) {
        throw Exception('Utilisateur non trouvé.');
      }

      final userData = json.decode(users[email]) as Map<String, dynamic>;

      if (userData['password'] != password) {
        throw Exception('Mot de passe incorrect.');
      }

      // Connecter
      await prefs.setString(_currentUserKey, email);
      await prefs.setString('demo_user_role', userData['role'] ?? 'user');
      await prefs.setString('demo_user_email', email);

      debugPrint('✅ Connexion réussie: $email (rôle: ${userData['role']})');
    } catch (e) {
      debugPrint('❌ Erreur connexion: $e');
      rethrow;
    }
  }

  /// Déconnexion
  static Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_currentUserKey);
    await prefs.remove('demo_user_role');
    await prefs.remove('demo_user_email');
    debugPrint('👋 Déconnexion réussie');
  }

  /// Récupérer l'utilisateur connecté
  static Future<String?> getCurrentUserEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentUserKey);
  }

  /// Vérifier si un utilisateur est connecté
  static Future<bool> isLoggedIn() async {
    final email = await getCurrentUserEmail();
    return email != null;
  }

  /// Créer une station mock pour les comptes station
  static Future<void> _createMockStation(String email, String name) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stationsRaw = prefs.getString('mock_stations') ?? '[]';
      final List<dynamic> stations = json.decode(stationsRaw);

      final id = DateTime.now().microsecondsSinceEpoch.toString();
      stations.add({
        'id': id,
        'name': name,
        'lat': 9.509, // Position par défaut Conakry
        'lng': -13.712,
        'fuel': 'Essence, Diesel',
        'hours': '24/7',
        'brand': null,
        'createdBy': email,
        'hasFuel': true,
        'createdAt': DateTime.now().toIso8601String(),
      });

      await prefs.setString('mock_stations', json.encode(stations));
      debugPrint('🏢 Station créée pour: $email');
    } catch (e) {
      debugPrint('⚠️ Erreur création station: $e');
    }
  }

  /// Récupérer les données d'un utilisateur
  static Future<Map<String, dynamic>?> getUserData(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_mockUsersKey) ?? '{}';
      final Map<String, dynamic> users = json.decode(raw);

      if (users.containsKey(email)) {
        final userData = json.decode(users[email]) as Map<String, dynamic>;
        final metaRaw = prefs.getString(_mockUsersMetaKey) ?? '{}';
        final Map<String, dynamic> meta = json.decode(metaRaw);
        final Map<String, dynamic> m =
            (meta[email] is Map) ? Map<String, dynamic>.from(meta[email]) : {};
        return {
          'email': email,
          'displayName': userData['displayName'],
          'role': userData['role'] ?? 'user',
          'createdAt': userData['createdAt'],
          'phone': m['phone'],
          'active': m['active'] ?? true,
        };
      }
      return null;
    } catch (e) {
      debugPrint('❌ Erreur getUserData: $e');
      return null;
    }
  }

  /// (Admin) Liste tous les comptes en mode démo.
  static Future<List<Map<String, dynamic>>> getAllUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_mockUsersKey) ?? '{}';
    final Map<String, dynamic> users = json.decode(raw);
    final metaRaw = prefs.getString(_mockUsersMetaKey) ?? '{}';
    final Map<String, dynamic> meta = json.decode(metaRaw);

    final list = <Map<String, dynamic>>[];
    for (final entry in users.entries) {
      final email = entry.key;
      final userData = json.decode(entry.value) as Map<String, dynamic>;
      final Map<String, dynamic> m =
          (meta[email] is Map) ? Map<String, dynamic>.from(meta[email]) : {};
      list.add({
        'email': email,
        'displayName': userData['displayName'] ?? '',
        'role': userData['role'] ?? 'user',
        'createdAt': userData['createdAt'],
        'phone': m['phone'],
        'active': m['active'] ?? true,
      });
    }

    list.sort((a, b) {
      final ra = (a['role'] ?? 'user').toString();
      final rb = (b['role'] ?? 'user').toString();
      if (ra != rb) return ra.compareTo(rb);
      return (a['displayName'] ?? '').toString().compareTo(
            (b['displayName'] ?? '').toString(),
          );
    });
    return list;
  }

  /// (Admin) Crée un compte sans connecter l'utilisateur.
  static Future<void> adminCreateUser({
    required String email,
    required String password,
    required String displayName,
    required String role,
    String? phone,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_mockUsersKey) ?? '{}';
    final Map<String, dynamic> users = json.decode(raw);
    if (users.containsKey(email)) {
      throw Exception('Cet email est déjà utilisé.');
    }

    users[email] = json.encode({
      'password': password,
      'displayName': displayName,
      'role': role,
      'createdAt': DateTime.now().toIso8601String(),
    });
    await prefs.setString(_mockUsersKey, json.encode(users));

    final metaRaw = prefs.getString(_mockUsersMetaKey) ?? '{}';
    final Map<String, dynamic> meta = json.decode(metaRaw);
    meta[email] = {
      'phone': phone,
      'active': true,
    };
    await prefs.setString(_mockUsersMetaKey, json.encode(meta));

    if (role == 'station') {
      await _createMockStation(email, displayName);
    }
  }

  /// (Admin) Mise à jour du profil utilisateur (nom, rôle, téléphone, actif).
  static Future<void> adminUpdateUser({
    required String email,
    String? displayName,
    String? role,
    String? phone,
    bool? active,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_mockUsersKey) ?? '{}';
    final Map<String, dynamic> users = json.decode(raw);
    if (!users.containsKey(email)) {
      throw Exception('Utilisateur non trouvé.');
    }

    final userData = json.decode(users[email]) as Map<String, dynamic>;
    if (displayName != null) userData['displayName'] = displayName;
    if (role != null) userData['role'] = role;
    users[email] = json.encode(userData);
    await prefs.setString(_mockUsersKey, json.encode(users));

    final metaRaw = prefs.getString(_mockUsersMetaKey) ?? '{}';
    final Map<String, dynamic> meta = json.decode(metaRaw);
    final Map<String, dynamic> m =
        (meta[email] is Map) ? Map<String, dynamic>.from(meta[email]) : {};
    if (phone != null) m['phone'] = phone;
    if (active != null) m['active'] = active;
    meta[email] = m;
    await prefs.setString(_mockUsersMetaKey, json.encode(meta));
  }

  /// (Admin) Suppression d'un compte en mode démo.
  static Future<void> adminDeleteUser(String email) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_mockUsersKey) ?? '{}';
    final Map<String, dynamic> users = json.decode(raw);
    users.remove(email);
    await prefs.setString(_mockUsersKey, json.encode(users));

    final metaRaw = prefs.getString(_mockUsersMetaKey) ?? '{}';
    final Map<String, dynamic> meta = json.decode(metaRaw);
    meta.remove(email);
    await prefs.setString(_mockUsersMetaKey, json.encode(meta));

    final current = prefs.getString(_currentUserKey);
    if (current == email) {
      await signOut();
    }
  }
}

/// Service pour gérer les stations (MODE DÉMO)
class FirebaseStationsService {
  static bool isConfigured() {
    return false; // FORCÉ EN MODE DÉMO
  }

  /// Récupérer toutes les stations
  static Future<List<Map<String, dynamic>>> getStations() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString('mock_stations') ?? '[]';
      final List<dynamic> stations = json.decode(raw);
      return stations.cast<Map<String, dynamic>>();
    } catch (e) {
      debugPrint('❌ Erreur getStations: $e');
      return [];
    }
  }

  /// Ajouter une station (ADMIN uniquement)
  static Future<void> addStation(Map<String, dynamic> stationData) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stationsRaw = prefs.getString('mock_stations') ?? '[]';
      final List<dynamic> stations = json.decode(stationsRaw);

      final id = DateTime.now().microsecondsSinceEpoch.toString();
      stationData['id'] = id;
      stationData['createdAt'] = DateTime.now().toIso8601String();

      stations.add(stationData);
      await prefs.setString('mock_stations', json.encode(stations));

      debugPrint('✅ Station ajoutée: ${stationData['name']}');
    } catch (e) {
      debugPrint('❌ Erreur addStation: $e');
      rethrow;
    }
  }

  /// Mettre à jour une station
  static Future<void> updateStation(
      String id, Map<String, dynamic> data) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stationsRaw = prefs.getString('mock_stations') ?? '[]';
      final List<dynamic> stations = json.decode(stationsRaw);

      final index = stations.indexWhere((s) => s['id'] == id);
      if (index != -1) {
        final station = stations[index] as Map<String, dynamic>;
        station.addAll(data);
        station['updatedAt'] = DateTime.now().toIso8601String();
        stations[index] = station;

        await prefs.setString('mock_stations', json.encode(stations));
        debugPrint('✅ Station mise à jour: $id');
      }
    } catch (e) {
      debugPrint('❌ Erreur updateStation: $e');
      rethrow;
    }
  }

  /// Supprimer une station
  static Future<void> deleteStation(String id) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final stationsRaw = prefs.getString('mock_stations') ?? '[]';
      final List<dynamic> stations = json.decode(stationsRaw);

      stations.removeWhere((s) => s['id'] == id);
      await prefs.setString('mock_stations', json.encode(stations));

      debugPrint('✅ Station supprimée: $id');
    } catch (e) {
      debugPrint('❌ Erreur deleteStation: $e');
      rethrow;
    }
  }
}
