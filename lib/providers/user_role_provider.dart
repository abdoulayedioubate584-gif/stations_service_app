import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/user_role_service.dart';

// Gestion des rôles (RBAC) : admin / station / user.
// Ces providers sont utilisés pour :
// - afficher/masquer des sections du menu (AppDrawer)
// - protéger des routes (RoleProtectedRoute)
// - adapter l'UI (permissions visibles)

/// Provider pour le rôle de l'utilisateur actuel
final userRoleProvider = FutureProvider<String>((ref) async {
  // Mode démo : le rôle est stocké localement (SharedPreferences).
  // Cela permet de faire tourner l'app sans Firebase.
  try {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString('demo_user_role');
    if (role != null && role.isNotEmpty) {
      return role;
    }
  } catch (e) {
    print('❌ Erreur lecture role: $e');
  }

  // Mode Firebase (ou fallback) : le service lit le rôle depuis la collection users.
  final role = await UserRoleService.getCurrentUserRole();
  return role ?? 'user';
});

/// Helpers: on dérive des booléens à partir du rôle courant.
/// Pratique pour afficher du conditionnel sans dupliquer des comparaisons partout.

/// Provider pour vérifier si l'utilisateur est admin
final isAdminProvider = FutureProvider<bool>((ref) async {
  final role = await ref.watch(userRoleProvider.future);
  return role == 'admin' || role == 'super_admin';
});

/// Provider pour vérifier si l'utilisateur est une station
final isStationProvider = FutureProvider<bool>((ref) async {
  final role = await ref.watch(userRoleProvider.future);
  return role == 'station';
});

/// Provider pour vérifier si l'utilisateur est un utilisateur simple
final isUserProvider = FutureProvider<bool>((ref) async {
  final role = await ref.watch(userRoleProvider.future);
  return role == 'user';
});

/// Provider pour les données complètes de l'utilisateur
final userDataProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  return await UserRoleService.getUserData();
});
