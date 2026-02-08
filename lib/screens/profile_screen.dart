import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/user_role_provider.dart';
import '../config/app_colors.dart';
import '../services/firebase_service.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  Uint8List? _photoBytes;
  bool _isPickingPhoto = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPhotoPath();
    });
  }

  Future<void> _loadPhotoPath() async {
    if (FirebaseAuthService.isConfigured()) {
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final email = prefs.getString('demo_user_email') ?? '';
    final key = email.isEmpty
        ? 'demo_user_photo_base64'
        : 'demo_user_photo_base64_$email';
    final encoded = prefs.getString(key);
    if (!mounted) return;
    if (encoded == null || encoded.trim().isEmpty) {
      setState(() => _photoBytes = null);
      return;
    }
    try {
      setState(() => _photoBytes = base64Decode(encoded));
    } catch (_) {
      setState(() => _photoBytes = null);
    }
  }

  Future<void> _pickPhotoFromGallery() async {
    if (FirebaseAuthService.isConfigured()) {
      return;
    }

    if (_isPickingPhoto) {
      return;
    }

    setState(() => _isPickingPhoto = true);

    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (picked == null) {
        return;
      }

      final bytes = await picked.readAsBytes();
      final encoded = base64Encode(bytes);

      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('demo_user_email') ?? '';
      final key = email.isEmpty
          ? 'demo_user_photo_base64'
          : 'demo_user_photo_base64_$email';
      await prefs.setString(key, encoded);

      if (!mounted) return;
      setState(() => _photoBytes = bytes);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Photo de profil mise à jour'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur sélection photo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isPickingPhoto = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final roleAsync = ref.watch(userRoleProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        backgroundColor: AppColors.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(userRoleProvider);
            },
            tooltip: 'Rafraîchir',
          ),
        ],
      ),
      body: roleAsync.when(
        data: (role) => _buildProfileContent(context, ref, user, role),
        loading: () => const Center(
          child: CircularProgressIndicator(),
        ),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              Text('Erreur: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.invalidate(userRoleProvider),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileContent(
    BuildContext context,
    WidgetRef ref,
    User? user,
    String role,
  ) {
    // Déterminer l'icône et la couleur selon le rôle
    IconData roleIcon;
    Color roleColor;
    String roleLabel;

    switch (role) {
      case 'admin':
        roleIcon = Icons.admin_panel_settings;
        roleColor = Colors.green;
        roleLabel = 'Administrateur';
        break;
      case 'station':
        roleIcon = Icons.local_gas_station;
        roleColor = Colors.blue;
        roleLabel = 'Station-service';
        break;
      default:
        roleIcon = Icons.person;
        roleColor = Colors.orange;
        roleLabel = 'Utilisateur';
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Avatar et rôle
        Center(
          child: Column(
            children: [
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: roleColor.withAlpha(51),
                  shape: BoxShape.circle,
                  border: Border.all(color: roleColor, width: 4),
                ),
                child: ClipOval(
                  child: _photoBytes != null
                      ? Image.memory(
                          _photoBytes!,
                          width: 120,
                          height: 120,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Icon(
                            roleIcon,
                            size: 60,
                            color: roleColor,
                          ),
                        )
                      : Icon(roleIcon, size: 60, color: roleColor),
                ),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _isPickingPhoto ? null : _pickPhotoFromGallery,
                icon: const Icon(Icons.photo_library),
                label: Text(_isPickingPhoto
                    ? 'Ouverture de la galerie...'
                    : 'Choisir une photo'),
              ),
              const SizedBox(height: 16),
              Text(
                user?.displayName ?? 'Utilisateur',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: roleColor.withAlpha(51),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: roleColor, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(roleIcon, size: 20, color: roleColor),
                    const SizedBox(width: 8),
                    Text(
                      roleLabel,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: roleColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),

        // Informations du compte
        const Text(
          'Informations du compte',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.email, color: AppColors.primary),
                title: const Text('Email'),
                subtitle: Text(user?.email ?? 'Non connecté'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.badge, color: AppColors.primary),
                title: const Text('Rôle'),
                subtitle: Text(role),
                trailing: Chip(
                  label: Text(roleLabel),
                  backgroundColor: roleColor.withAlpha(51),
                  side: BorderSide(color: roleColor),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(
                  FirebaseAuthService.isConfigured()
                      ? Icons.cloud_done
                      : Icons.cloud_off,
                  color: FirebaseAuthService.isConfigured()
                      ? Colors.green
                      : Colors.orange,
                ),
                title: const Text('Mode'),
                subtitle: Text(
                  FirebaseAuthService.isConfigured()
                      ? 'Connecté à Firebase'
                      : 'Mode démo (local)',
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Permissions
        const Text(
          'Permissions et accès',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        if (role == 'admin' || role == 'super_admin') ...[
          _buildPermissionCard(
            'Tableau de bord admin',
            'Accès complet à la gestion',
            Icons.dashboard,
            Colors.green,
            true,
          ),
          _buildPermissionCard(
            'Gérer les stations',
            'Ajouter, modifier, supprimer',
            Icons.edit,
            Colors.green,
            true,
          ),
          _buildPermissionCard(
            'Gérer les utilisateurs',
            'Voir et modifier les rôles',
            Icons.people,
            Colors.green,
            true,
          ),
        ],

        if (role == 'station') ...[
          _buildPermissionCard(
            'Mettre à jour le statut',
            'Gérer la disponibilité du carburant',
            Icons.local_gas_station,
            Colors.blue,
            true,
          ),
          _buildPermissionCard(
            'Envoyer des notifications',
            'Alerter les utilisateurs',
            Icons.notifications_active,
            Colors.blue,
            true,
          ),
          _buildPermissionCard(
            'Tableau de bord admin',
            'Accès réservé aux admins',
            Icons.dashboard,
            Colors.grey,
            false,
          ),
        ],

        if (role == 'user') ...[
          _buildPermissionCard(
            'Consulter les stations',
            'Voir toutes les stations sur la carte',
            Icons.map,
            Colors.orange,
            true,
          ),
          _buildPermissionCard(
            'Gérer les favoris',
            'Enregistrer vos stations préférées',
            Icons.favorite,
            Colors.orange,
            true,
          ),
          _buildPermissionCard(
            'Recevoir des notifications',
            'Alertes de disponibilité',
            Icons.notifications,
            Colors.orange,
            true,
          ),
          _buildPermissionCard(
            'Gérer les stations',
            'Accès réservé aux admins',
            Icons.edit,
            Colors.grey,
            false,
          ),
        ],

        const SizedBox(height: 24),

        // Actions
        const Text(
          'Actions',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        // Bouton changer de rôle (admin uniquement, mode démo)
        if (!FirebaseAuthService.isConfigured() &&
            (role == 'admin' || role == 'super_admin')) ...[
          ElevatedButton.icon(
            onPressed: () => _showRoleChangeDialog(context, ref, role),
            icon: const Icon(Icons.swap_horiz),
            label: const Text('Changer de rôle (Mode démo)'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
          const SizedBox(height: 8),
        ],

        // Bouton de rafraîchissement
        OutlinedButton.icon(
          onPressed: () {
            ref.invalidate(userRoleProvider);
          },
          icon: const Icon(Icons.refresh),
          label: const Text('Rafraîchir le profil'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),

        const SizedBox(height: 8),

        // Bouton de déconnexion
        ElevatedButton.icon(
          onPressed: () => _handleLogout(context),
          icon: const Icon(Icons.logout),
          label: const Text('Déconnexion'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),

        const SizedBox(height: 32),
      ],
    );
  }

  Widget _buildPermissionCard(
    String title,
    String subtitle,
    IconData icon,
    Color color,
    bool hasAccess,
  ) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: Icon(
          hasAccess ? Icons.check_circle : Icons.cancel,
          color: hasAccess ? Colors.green : Colors.red,
        ),
      ),
    );
  }

  Future<void> _showRoleChangeDialog(
    BuildContext context,
    WidgetRef ref,
    String currentRole,
  ) async {
    final roles = {
      'admin': {
        'label': 'Administrateur',
        'icon': Icons.admin_panel_settings,
        'color': Colors.green
      },
      'station': {
        'label': 'Station-service',
        'icon': Icons.local_gas_station,
        'color': Colors.blue
      },
      'user': {
        'label': 'Utilisateur',
        'icon': Icons.person,
        'color': Colors.orange
      },
    };

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Changer de rôle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: roles.entries.map((entry) {
            final isSelected = entry.key == currentRole;
            return ListTile(
              leading: Icon(
                entry.value['icon'] as IconData,
                color: entry.value['color'] as Color,
              ),
              title: Text(entry.value['label'] as String),
              trailing: isSelected
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : null,
              onTap: () async {
                final prefs = await SharedPreferences.getInstance();
                await prefs.setString('demo_user_role', entry.key);
                ref.invalidate(userRoleProvider);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('✅ Rôle changé en ${entry.value['label']}'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
            );
          }).toList(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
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
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Déconnexion'),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await FirebaseAuthService.signOut();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('demo_user_role');

      if (context.mounted) {
        Navigator.of(context).pushReplacementNamed('/auth');
      }
    }
  }
}
