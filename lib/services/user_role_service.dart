import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_service.dart';

/// Service de gestion des rôles utilisateurs
class UserRoleService {
  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  /// Récupérer le rôle de l'utilisateur actuel
  static Future<String?> getCurrentUserRole() async {
    // MODE DÉMO : Si Firebase non configuré
    if (!FirebaseAuthService.isConfigured()) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final role = prefs.getString('demo_user_role');
        debugPrint('🎭 Rôle mode démo: $role');
        return role ?? 'user';
      } catch (e) {
        debugPrint('❌ Erreur récupération rôle démo: $e');
        return 'user';
      }
    }

    // MODE FIREBASE
    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (!doc.exists) return 'user';
      return doc.data()?['role'] as String? ?? 'user';
    } catch (e) {
      debugPrint('❌ Erreur récupération rôle: $e');
      return 'user';
    }
  }

  /// Vérifier si l'utilisateur actuel est admin
  static Future<bool> isAdmin() async {
    final role = await getCurrentUserRole();
    return role == 'admin' || role == 'super_admin';
  }

  /// Vérifier si l'utilisateur actuel est une station
  static Future<bool> isStation() async {
    final role = await getCurrentUserRole();
    return role == 'station';
  }

  /// Vérifier si l'utilisateur actuel est un utilisateur simple
  static Future<bool> isUser() async {
    final role = await getCurrentUserRole();
    return role == 'user';
  }

  /// Définir le rôle d'un utilisateur (Admin uniquement)
  static Future<void> setUserRole(String uid, String role) async {
    // Vérifier que l'utilisateur actuel est admin
    if (!await isAdmin()) {
      throw Exception(
          'Permission refusée: seul un admin peut modifier les rôles');
    }

    if (!['admin', 'super_admin', 'station', 'user'].contains(role)) {
      throw Exception('Rôle invalide: $role');
    }

    await _firestore.collection('users').doc(uid).update({
      'role': role,
      'roleUpdatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Récupérer les informations complètes de l'utilisateur
  static Future<Map<String, dynamic>?> getUserData() async {
    // MODE DÉMO : Firebase non configuré → on lit depuis SharedPreferences.
    if (!FirebaseAuthService.isConfigured()) {
      try {
        final prefs = await SharedPreferences.getInstance();
        final email = prefs.getString('demo_user_email') ??
            (await FirebaseAuthService.getCurrentUserEmail()) ??
            '';
        if (email.trim().isEmpty) return null;
        return await FirebaseAuthService.getUserData(email);
      } catch (e) {
        debugPrint('❌ Erreur récupération données utilisateur démo: $e');
        return null;
      }
    }

    final user = _auth.currentUser;
    if (user == null) return null;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (!doc.exists) return null;

      return {
        'uid': user.uid,
        'email': user.email,
        'displayName': user.displayName ?? doc.data()?['displayName'],
        'role': doc.data()?['role'] ?? 'user',
        'createdAt': doc.data()?['createdAt'],
      };
    } catch (e) {
      debugPrint('❌ Erreur récupération données utilisateur: $e');
      return null;
    }
  }
}

/// Widget de protection des routes basé sur les rôles
class RoleProtectedRoute extends StatefulWidget {
  final Widget child;
  final List<String> allowedRoles;
  final Widget? fallbackWidget;
  final String? redirectRoute;

  const RoleProtectedRoute({
    Key? key,
    required this.child,
    required this.allowedRoles,
    this.fallbackWidget,
    this.redirectRoute,
  }) : super(key: key);

  @override
  State<RoleProtectedRoute> createState() => _RoleProtectedRouteState();
}

class _RoleProtectedRouteState extends State<RoleProtectedRoute> {
  bool _isLoading = true;
  bool _hasAccess = false;
  String? _userRole;

  @override
  void initState() {
    super.initState();
    _checkAccess();
  }

  Future<void> _checkAccess() async {
    try {
      final role = await UserRoleService.getCurrentUserRole();
      setState(() {
        _userRole = role;
        _hasAccess = role != null && widget.allowedRoles.contains(role);
        _isLoading = false;
      });

      // Redirection si pas d'accès
      if (!_hasAccess && widget.redirectRoute != null && mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          Navigator.of(context).pushReplacementNamed(widget.redirectRoute!);
        });
      }
    } catch (e) {
      debugPrint('❌ Erreur vérification accès: $e');
      setState(() {
        _hasAccess = false;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!_hasAccess) {
      return widget.fallbackWidget ??
          Scaffold(
            appBar: AppBar(
              title: const Text('Accès refusé'),
              backgroundColor: Colors.red,
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.lock,
                      size: 80,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Accès refusé',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.withValues(alpha: 26),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Colors.red.withValues(alpha: 77),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Votre rôle : ${_userRole ?? "non défini"}',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Rôles requis : ${widget.allowedRoles.join(", ")}',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pushReplacementNamed('/home');
                      },
                      icon: const Icon(Icons.home),
                      label: const Text('Retour à l\'accueil'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
    }

    return widget.child;
  }
}
