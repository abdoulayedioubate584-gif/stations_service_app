import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/user_role_provider.dart';
import '../providers/view_mode_provider.dart';
import '../services/firebase_service.dart';
import '../config/app_colors.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final roleAsync = ref.watch(userRoleProvider);
    final user = FirebaseAuth.instance.currentUser;
    final userDataAsync = ref.watch(userDataProvider);

    return Drawer(
      child: roleAsync.when(
        data: (role) => userDataAsync.when(
          data: (userData) => _buildDrawerContent(
            context,
            ref,
            user,
            role,
            userData: userData,
          ),
          loading: () => _buildDrawerContent(context, ref, user, role),
          error: (_, __) => _buildDrawerContent(context, ref, user, role),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, color: Colors.red),
              const SizedBox(height: 8),
              Text('Erreur: $error'),
              TextButton(
                onPressed: () => ref.invalidate(userRoleProvider),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerContent(
    BuildContext context,
    WidgetRef ref,
    User? user,
    String role, {
    Map<String, dynamic>? userData,
  }) {
    // Déterminer les couleurs selon le rôle
    Color roleColor;
    IconData roleIcon;
    String roleLabel;

    switch (role) {
      case 'admin':
        roleColor = Colors.green;
        roleIcon = Icons.admin_panel_settings;
        roleLabel = 'Administrateur';
        break;
      case 'station':
        roleColor = Colors.blue;
        roleIcon = Icons.local_gas_station;
        roleLabel = 'Station-service';
        break;
      default:
        roleColor = Colors.orange;
        roleIcon = Icons.person;
        roleLabel = 'Utilisateur';
    }

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        // Header avec gradient
        UserAccountsDrawerHeader(
          decoration: const BoxDecoration(
            gradient: AppColors.primaryGradient,
          ),
          currentAccountPicture: CircleAvatar(
            backgroundColor: Colors.white,
            child: Icon(roleIcon, color: roleColor, size: 40),
          ),
          accountName: Text(
            user?.displayName ??
                (userData?['displayName'] as String?) ??
                'Utilisateur',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          accountEmail: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user?.email ??
                    (userData?['email'] as String?) ??
                    'Non connecté',
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(51),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(roleIcon, size: 14, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      roleLabel,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Navigation commune à tous
        ListTile(
          leading: const Icon(Icons.home, color: AppColors.primary),
          title: const Text('Accueil'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushReplacementNamed(context, '/home');
          },
        ),

        ListTile(
          leading: const Icon(Icons.map, color: AppColors.primary),
          title: const Text('Carte des stations'),
          onTap: () {
            Navigator.pop(context);
            // La carte est déjà sur l'écran d'accueil
          },
        ),

        ListTile(
          leading: const Icon(Icons.map_outlined, color: AppColors.primary),
          title: const Text('Vue carte'),
          trailing: ref.watch(isMapViewProvider)
              ? const Icon(Icons.check, color: AppColors.primary)
              : null,
          onTap: () {
            ref.read(isMapViewProvider.notifier).state = true;
            Navigator.pop(context);
          },
        ),

        ListTile(
          leading:
              const Icon(Icons.format_list_bulleted, color: AppColors.primary),
          title: const Text('Vue liste'),
          trailing: !ref.watch(isMapViewProvider)
              ? const Icon(Icons.check, color: AppColors.primary)
              : null,
          onTap: () {
            ref.read(isMapViewProvider.notifier).state = false;
            Navigator.pop(context);
          },
        ),

        ListTile(
          leading: const Icon(Icons.favorite, color: AppColors.primary),
          title: const Text('Mes favoris'),
          onTap: () {
            Navigator.pop(context);
            // Naviguer vers l'onglet favoris
          },
        ),

        ListTile(
          leading: const Icon(Icons.notifications, color: AppColors.primary),
          title: const Text('Notifications'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/notifications');
          },
        ),

        ListTile(
          leading: const Icon(Icons.history, color: AppColors.primary),
          title: const Text('Historique des trajets'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/trip-history');
          },
        ),

        const Divider(),

        // Section Admin
        if (role == 'admin' || role == 'super_admin') ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'ADMINISTRATION',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard, color: Colors.green),
            title: const Text('Tableau de bord'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green.withAlpha(51),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Admin',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/admin');
            },
          ),
          ListTile(
            leading: const Icon(Icons.add_circle, color: Colors.green),
            title: const Text('Ajouter une station'),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/add-station');
            },
          ),
          const Divider(),
        ],

        // Section Station
        if (role == 'station') ...[
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'GESTION STATION',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.storefront, color: Colors.blue),
            title: const Text('Profil de ma station'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.withAlpha(51),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Station',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/station-profile');
            },
          ),
          ListTile(
            leading: const Icon(Icons.local_gas_station, color: Colors.blue),
            title: const Text('Statut de ma station'),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.blue.withAlpha(51),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Station',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/station-status');
            },
          ),
          const Divider(),
        ],

        // Profil (pour tous)
        ListTile(
          leading: const Icon(Icons.person, color: AppColors.primary),
          title: const Text('Mon profil'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/profile');
          },
        ),

        // À propos
        ListTile(
          leading: const Icon(Icons.info, color: AppColors.primary),
          title: const Text('À propos'),
          onTap: () {
            Navigator.pop(context);
            Navigator.pushNamed(context, '/about');
          },
        ),

        const Divider(),

        // Mode démo indicator
        if (!FirebaseAuthService.isConfigured())
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.withAlpha(26),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(Icons.info, color: Colors.orange, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Mode démo activé',
                    style: TextStyle(color: Colors.orange[800]),
                  ),
                ),
              ],
            ),
          ),

        // Déconnexion
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text(
            'Déconnexion',
            style: TextStyle(color: Colors.red),
          ),
          onTap: () async {
            final confirm = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Déconnexion'),
                content: const Text('Voulez-vous vraiment vous déconnecter ?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Annuler'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: const Text('Déconnexion'),
                  ),
                ],
              ),
            );

            if (confirm == true && context.mounted) {
              await FirebaseAuthService.signOut();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('/auth');
              }
            }
          },
        ),

        const SizedBox(height: 16),
      ],
    );
  }
}
