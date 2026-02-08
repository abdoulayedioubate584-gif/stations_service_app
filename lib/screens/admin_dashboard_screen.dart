import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/station.dart';
import '../providers/firebase_stations_provider.dart';
import '../config/app_colors.dart';
import '../providers/demo_users_provider.dart';
import '../services/firebase_service.dart';

/// Écran du tableau de bord administrateur
class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late final TextEditingController _searchController;

  Widget _fuelChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.grey.withAlpha(26),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.black87,
        ),
      ),
    );
  }

  List<Widget> _stationFuelChips(Station station) {
    final raw = station.fuel.toLowerCase();
    final chips = <Widget>[];

    if (raw.contains('essence')) chips.add(_fuelChip('Essence'));
    if (raw.contains('diesel') ||
        raw.contains('gasoil') ||
        raw.contains('gazole')) {
      chips.add(_fuelChip('Diesel'));
    }
    if (raw.contains('super')) chips.add(_fuelChip('Super'));
    if (raw.contains('gpl') || raw.contains('gaz')) chips.add(_fuelChip('Gaz'));

    if (chips.isEmpty) {
      final parts = station.fuel
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      for (final p in parts.take(3)) {
        chips.add(_fuelChip(p));
      }
    }

    if (chips.isEmpty) chips.add(_fuelChip('Carburant'));
    return chips.take(3).toList();
  }

  Widget _buildSegmentedTabs() {
    final labels = const ['Stations', 'Utilisateurs', 'Admins'];
    return Container(
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.grey.withAlpha(26),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: List.generate(labels.length, (i) {
          final selected = _tabController.index == i;
          return Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () {
                _tabController.animateTo(i);
                _searchController.clear();
                setState(() {});
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  labels[i],
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: selected ? Colors.black87 : Colors.black54,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _searchController = TextEditingController();
    _tabController.addListener(() {
      if (!mounted) return;
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    assert(() {
      _buildOverviewTab(const <Station>[]);
      _buildAddStationTab();
      _buildDetailRow('', '');
      return true;
    }());
    final stationsAsync = ref.watch(stationsCrudProvider);
    final usersAsync = ref.watch(demoUsersProvider);

    String hint;
    if (_tabController.index == 1) {
      hint = 'Rechercher un utilisateur...';
    } else if (_tabController.index == 2) {
      hint = 'Rechercher un admin...';
    } else {
      hint = 'Rechercher une station...';
    }

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dashboard Admin',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            SizedBox(height: 2),
            Text(
              'Gestion complète',
              style: TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              ref.read(stationsCrudProvider.notifier).refresh();
              ref.read(demoUsersProvider.notifier).refresh();
            },
            tooltip: 'Actualiser',
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () async {
              await FirebaseAuthService.signOut();
              if (!context.mounted) return;
              Navigator.of(context)
                  .pushNamedAndRemoveUntil('/auth', (r) => false);
            },
            tooltip: 'Déconnexion',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: stationsAsync.when(
              data: (stations) {
                final allUsers =
                    usersAsync.value ?? const <Map<String, dynamic>>[];
                final users = allUsers
                    .where((u) => (u['role'] ?? 'user') == 'user')
                    .toList();
                final admins = allUsers.where((u) {
                  final r = (u['role'] ?? 'user').toString();
                  return r == 'admin' || r == 'super_admin';
                }).toList();

                return Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        title: 'Stations',
                        value: '${stations.length}',
                        icon: Icons.local_gas_station,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        title: 'Utilisateurs',
                        value: '${users.length}',
                        icon: Icons.people,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildStatCard(
                        title: 'Admins',
                        value: '${admins.length}',
                        icon: Icons.verified_user,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ],
                );
              },
              loading: () => const SizedBox(
                height: 90,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, st) => const SizedBox.shrink(),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildSegmentedTabs(),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: hint,
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (_tabController.index == 0) {
                        _openCreateStationDialog();
                      } else if (_tabController.index == 1) {
                        _openCreateUserDialog(role: 'user');
                      } else {
                        _openCreateUserDialog(role: 'admin');
                      }
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _tabController.index == 2
                          ? Colors.deepPurple
                          : (_tabController.index == 1
                              ? Colors.blue
                              : AppColors.primary),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Contenu
          Expanded(
            child: stationsAsync.when(
              data: (stations) {
                final query = _searchController.text.trim().toLowerCase();
                final filteredStations = query.isEmpty
                    ? stations
                    : stations
                        .where(
                          (s) => s.name.toLowerCase().contains(query),
                        )
                        .toList();

                final allUsers =
                    usersAsync.value ?? const <Map<String, dynamic>>[];
                final rawUsers = allUsers
                    .where((u) => (u['role'] ?? 'user') == 'user')
                    .toList();
                final rawAdmins = allUsers.where((u) {
                  final r = (u['role'] ?? 'user').toString();
                  return r == 'admin' || r == 'super_admin';
                }).toList();

                List<Map<String, dynamic>> filterUsers(
                    List<Map<String, dynamic>> list) {
                  if (query.isEmpty) return list;
                  return list.where((u) {
                    final name =
                        (u['displayName'] ?? '').toString().toLowerCase();
                    final email = (u['email'] ?? '').toString().toLowerCase();
                    return name.contains(query) || email.contains(query);
                  }).toList();
                }

                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildStationsListTab(filteredStations),
                    _buildUsersListTab(filterUsers(rawUsers),
                        title: 'Utilisateurs'),
                    _buildUsersListTab(filterUsers(rawAdmins),
                        title: 'Administrateurs'),
                  ],
                );
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('Erreur: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        ref.read(stationsCrudProvider.notifier).refresh();
                        ref.read(demoUsersProvider.notifier).refresh();
                      },
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openCreateStationDialog() async {
    final nameController = TextEditingController();
    final brandController = TextEditingController();
    final latController = TextEditingController(text: '9.5092');
    final lngController = TextEditingController(text: '-13.7122');
    final fuelController =
        TextEditingController(text: 'Essence, Diesel, Super');
    final hoursController = TextEditingController(text: '24h/24, 7j/7');
    final servicesController =
        TextEditingController(text: 'Lavage, Boutique, Gonflage');

    final created = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouvelle station'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nom de la station',
                    hintText: 'Ex: Total Kaloum',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: brandController,
                  decoration: const InputDecoration(
                    labelText: 'Marque',
                    hintText: 'Ex: Total Energies',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: latController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Latitude',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: lngController,
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        decoration: const InputDecoration(
                          labelText: 'Longitude',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: fuelController,
                  decoration: const InputDecoration(
                    labelText: 'Carburants (séparés par des virgules)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: hoursController,
                  decoration: const InputDecoration(
                    labelText: 'Horaires',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: servicesController,
                  decoration: const InputDecoration(
                    labelText: 'Services (séparés par des virgules)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Créer'),
          ),
        ],
      ),
    );

    if (created == true) {
      try {
        final name = nameController.text.trim();
        final lat = double.tryParse(latController.text.trim());
        final lng = double.tryParse(lngController.text.trim());
        final fuel = fuelController.text.trim();
        final hours = hoursController.text.trim();
        if (name.isEmpty ||
            lat == null ||
            lng == null ||
            fuel.isEmpty ||
            hours.isEmpty) {
          throw Exception('Veuillez remplir correctement les champs.');
        }
        final stationData = {
          'name': name,
          'brand': brandController.text.trim().isEmpty
              ? null
              : brandController.text.trim(),
          'lat': lat,
          'lng': lng,
          'fuel': fuel,
          'hours': hours,
          'services': servicesController.text.trim(),
          'hasFuel': true,
        };
        await ref.read(stationsCrudProvider.notifier).addStation(stationData);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('❌ Erreur: $e')));
        }
      }
    }

    nameController.dispose();
    brandController.dispose();
    latController.dispose();
    lngController.dispose();
    fuelController.dispose();
    hoursController.dispose();
    servicesController.dispose();
  }

  Future<void> _openCreateUserDialog({required String role}) async {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final passwordController = TextEditingController();
    bool obscure = true;

    final created = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(role == 'admin' ? 'Nouvel admin' : 'Nouvel utilisateur'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom',
                      border: OutlineInputBorder(),
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: emailController,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Téléphone',
                      border: OutlineInputBorder(),
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  if (role == 'admin')
                    DropdownButtonFormField<String>(
                      initialValue: 'admin',
                      decoration: const InputDecoration(
                        labelText: 'Type admin',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'admin',
                          child: Text('Admin'),
                        ),
                        DropdownMenuItem(
                          value: 'super_admin',
                          child: Text('Super Admin'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          role = v;
                        }
                      },
                    ),
                  if (role == 'admin') const SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: obscure,
                    decoration: InputDecoration(
                      labelText: 'Mot de passe',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: Icon(
                            obscure ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => obscure = !obscure),
                      ),
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    role == 'admin' ? Colors.deepPurple : Colors.blue,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );

    if (created == true) {
      try {
        final email = emailController.text.trim();
        final password = passwordController.text.trim();
        final displayName = nameController.text.trim();
        if (email.isEmpty || password.isEmpty || displayName.isEmpty) {
          throw Exception('Veuillez remplir correctement les champs.');
        }
        await ref.read(demoUsersProvider.notifier).createUser(
              email: email,
              password: password,
              displayName: displayName,
              role: role,
              phone: phoneController.text.trim().isEmpty
                  ? null
                  : phoneController.text.trim(),
            );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('❌ Erreur: $e')));
        }
      }
    }

    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
  }

  Future<void> _openEditUserDialog(
    Map<String, dynamic> user, {
    required String title,
  }) async {
    final email = (user['email'] ?? '').toString();
    final nameController =
        TextEditingController(text: (user['displayName'] ?? '').toString());
    final phoneController =
        TextEditingController(text: (user['phone'] ?? '').toString());
    bool active = user['active'] == true;
    String role = (user['role'] ?? 'user').toString();

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Modifier'),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom',
                      border: OutlineInputBorder(),
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    enabled: false,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      border: const OutlineInputBorder(),
                      hintText: email,
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: phoneController,
                    decoration: const InputDecoration(
                      labelText: 'Téléphone',
                      border: OutlineInputBorder(),
                    ),
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 12),
                  if (title == 'Administrateurs')
                    DropdownButtonFormField<String>(
                      initialValue:
                          role == 'super_admin' ? 'super_admin' : 'admin',
                      decoration: const InputDecoration(
                        labelText: 'Type admin',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'admin',
                          child: Text('Admin'),
                        ),
                        DropdownMenuItem(
                          value: 'super_admin',
                          child: Text('Super Admin'),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) setState(() => role = v);
                      },
                    ),
                  if (title == 'Administrateurs') const SizedBox(height: 12),
                  SwitchListTile(
                    value: active,
                    onChanged: (v) => setState(() => active = v),
                    title: const Text('Actif'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              style: ElevatedButton.styleFrom(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              child: const Text('Enregistrer'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      try {
        await ref.read(demoUsersProvider.notifier).updateUser(
              email: email,
              displayName: nameController.text.trim(),
              role: title == 'Administrateurs' ? role : 'user',
              phone: phoneController.text.trim().isEmpty
                  ? null
                  : phoneController.text.trim(),
              active: active,
            );
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text('❌ Erreur: $e')));
        }
      }
    }

    nameController.dispose();
    phoneController.dispose();
  }

  Widget _buildUsersListTab(List<Map<String, dynamic>> users,
      {required String title}) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        final name = (user['displayName'] ?? '').toString();
        final email = (user['email'] ?? '').toString();
        final phone = (user['phone'] ?? '').toString();
        final active = user['active'] == true;
        final role = (user['role'] ?? 'user').toString();

        final isAdminList = title == 'Administrateurs';
        final avatarColor = isAdminList ? Colors.deepPurple : Colors.blue;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.grey.withAlpha(38)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            leading: CircleAvatar(
              radius: 22,
              backgroundColor: avatarColor.withAlpha(26),
              child: Icon(Icons.person, color: avatarColor, size: 26),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    name.isEmpty ? email : name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (active)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.green.withAlpha(26),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Actif',
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                if (isAdminList && role == 'super_admin')
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.withAlpha(26),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: const Text(
                        'Super Admin',
                        style: TextStyle(
                          color: Colors.deepPurple,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 6),
                Text(
                  email,
                  style: const TextStyle(fontSize: 13),
                ),
                if (phone.isNotEmpty)
                  Text(
                    phone,
                    style: const TextStyle(fontSize: 13),
                  ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: active ? 'Désactiver' : 'Activer',
                  icon: Icon(
                    active ? Icons.toggle_on : Icons.toggle_off,
                    color: active ? Colors.green : Colors.grey,
                    size: 30,
                  ),
                  visualDensity: VisualDensity.standard,
                  onPressed: () async {
                    try {
                      await ref.read(demoUsersProvider.notifier).updateUser(
                            email: email,
                            active: !active,
                          );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            !active ? '✅ Compte activé' : '⛔ Compte désactivé',
                          ),
                        ),
                      );
                    } catch (e) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Erreur: $e')),
                      );
                    }
                  },
                ),
                IconButton(
                  tooltip: 'Modifier',
                  icon: const Icon(Icons.edit, color: Colors.blue, size: 26),
                  visualDensity: VisualDensity.standard,
                  onPressed: () => _openEditUserDialog(
                    user,
                    title: title,
                  ),
                ),
                IconButton(
                  tooltip: 'Supprimer',
                  icon: const Icon(Icons.delete, color: Colors.red, size: 26),
                  visualDensity: VisualDensity.standard,
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Supprimer'),
                        content: Text('Supprimer $email ?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Annuler'),
                          ),
                          ElevatedButton(
                            onPressed: () => Navigator.pop(context, true),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.red,
                              foregroundColor: Colors.white,
                            ),
                            child: const Text('Supprimer'),
                          ),
                        ],
                      ),
                    );
                    if (confirm == true) {
                      await ref
                          .read(demoUsersProvider.notifier)
                          .deleteUser(email);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Onglet 1 : Vue d'ensemble avec statistiques
  Widget _buildOverviewTab(List<Station> stations) {
    final totalStations = stations.length;
    final brands = <String>{};
    final fuelTypes = <String>{};

    for (var station in stations) {
      if (station.brand != null) brands.add(station.brand!);
      station.fuel.split(',').forEach((f) => fuelTypes.add(f.trim()));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Total Stations',
                  value: '$totalStations',
                  icon: Icons.local_gas_station,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: 'Marques',
                  value: '${brands.length}',
                  icon: Icons.business,
                  color: AppColors.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  title: 'Types Carburant',
                  value: '${fuelTypes.length}',
                  icon: Icons.local_offer,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  title: '24/7 Stations',
                  value:
                      '${stations.where((s) => s.hours.contains('24')).length}',
                  icon: Icons.access_time,
                  color: AppColors.info,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Text(
            'Répartition par marque',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...brands.map((brand) {
            final count = stations.where((s) => s.brand == brand).length;
            final percentage = totalStations > 0
                ? (count / totalStations * 100).toStringAsFixed(1)
                : '0';

            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.getBrandColor(brand),
                    child: Text(
                      '$count',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(brand),
                  trailing: Text(
                    '$percentage%',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  /// Onglet 2 : Liste des stations avec actions
  Widget _buildStationsListTab(List<Station> stations) {
    if (stations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_gas_station_outlined,
                size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Aucune station',
              style: TextStyle(fontSize: 20, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            const Text('Ajoutez votre première station !'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: stations.length,
      itemBuilder: (context, index) {
        final station = stations[index];
        final enabled = !(station.isClosed);
        final brand = (station.brand?.trim().isNotEmpty ?? false)
            ? station.brand!
            : 'Station';
        final chips = _stationFuelChips(station);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.grey.withAlpha(38)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 88,
                    height: 66,
                    color: Colors.grey.withAlpha(26),
                    child: const Icon(
                      Icons.local_gas_station,
                      color: Colors.grey,
                      size: 30,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        station.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        brand,
                        style: const TextStyle(
                            fontSize: 13, color: Colors.black54),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: chips,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  children: [
                    IconButton(
                      tooltip: enabled ? 'Désactiver' : 'Activer',
                      icon: Icon(
                        enabled ? Icons.toggle_on : Icons.toggle_off,
                        color: enabled ? Colors.green : Colors.grey,
                        size: 30,
                      ),
                      visualDensity: VisualDensity.standard,
                      onPressed: () async {
                        if (station.id == null) return;
                        try {
                          await ref
                              .read(stationsCrudProvider.notifier)
                              .updateStation(
                            station.id!,
                            {
                              'isAvailable': !enabled,
                              'availableFuels': enabled
                                  ? {
                                      'essence': false,
                                      'gasoil': false,
                                      'gaz': false,
                                    }
                                  : null,
                            },
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                !enabled
                                    ? '✅ Station activée'
                                    : '⛔ Station désactivée',
                              ),
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Erreur: $e')),
                          );
                        }
                      },
                    ),
                    IconButton(
                      tooltip: 'Modifier',
                      icon:
                          const Icon(Icons.edit, color: Colors.blue, size: 26),
                      visualDensity: VisualDensity.standard,
                      onPressed: () => _editStation(station),
                    ),
                    IconButton(
                      tooltip: 'Supprimer',
                      icon:
                          const Icon(Icons.delete, color: Colors.red, size: 26),
                      visualDensity: VisualDensity.standard,
                      onPressed: () => _deleteStation(station),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Onglet 3 : Ajouter une nouvelle station
  Widget _buildAddStationTab() {
    final nameController = TextEditingController();
    final latController = TextEditingController();
    final lngController = TextEditingController();
    final fuelController = TextEditingController();
    final hoursController = TextEditingController();
    final brandController = TextEditingController();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ajouter une nouvelle station',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Nom de la station *',
              hintText: 'Ex: Total - Kaloum',
              prefixIcon: Icon(Icons.location_on),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: latController,
                  decoration: const InputDecoration(
                    labelText: 'Latitude *',
                    hintText: 'Ex: 9.5125',
                    prefixIcon: Icon(Icons.map),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: lngController,
                  decoration: const InputDecoration(
                    labelText: 'Longitude *',
                    hintText: 'Ex: -13.7125',
                    prefixIcon: Icon(Icons.map),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: fuelController,
            decoration: const InputDecoration(
              labelText: 'Types de carburant *',
              hintText: 'Ex: Essence, Diesel, GPL',
              prefixIcon: Icon(Icons.local_offer),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: hoursController,
            decoration: const InputDecoration(
              labelText: 'Horaires *',
              hintText: 'Ex: 24/7 ou 06:00 - 22:00',
              prefixIcon: Icon(Icons.access_time),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: brandController,
            decoration: const InputDecoration(
              labelText: 'Marque',
              hintText: 'Ex: Total, Shell, Oilibya...',
              prefixIcon: Icon(Icons.business),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: () => _addNewStation(
                nameController,
                latController,
                lngController,
                fuelController,
                hoursController,
                brandController,
              ),
              icon: const Icon(Icons.add),
              label: const Text('Ajouter la station'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  /// Actions
  Future<void> _addNewStation(
    TextEditingController nameController,
    TextEditingController latController,
    TextEditingController lngController,
    TextEditingController fuelController,
    TextEditingController hoursController,
    TextEditingController brandController,
  ) async {
    final name = nameController.text.trim();
    final lat = latController.text.trim();
    final lng = lngController.text.trim();
    final fuel = fuelController.text.trim();
    final hours = hoursController.text.trim();
    final brand = brandController.text.trim();

    if (name.isEmpty ||
        lat.isEmpty ||
        lng.isEmpty ||
        fuel.isEmpty ||
        hours.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Veuillez remplir tous les champs obligatoires')),
      );
      return;
    }

    try {
      // Créer les données de la station
      final stationData = {
        'name': name,
        'lat': double.parse(lat),
        'lng': double.parse(lng),
        'fuel': fuel,
        'hours': hours,
        'brand': brand.isEmpty ? null : brand,
        'hasFuel': true,
      };

      if (mounted) {
        // Clear form
        nameController.clear();
        latController.clear();
        lngController.clear();
        fuelController.clear();
        hoursController.clear();
        brandController.clear();

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Station ajoutée avec succès !'),
            backgroundColor: Colors.green,
          ),
        );
        await ref.read(stationsCrudProvider.notifier).addStation(stationData);
        _tabController.animateTo(1);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Erreur: $e')),
        );
      }
    }
  }

  Future<void> _editStation(Station station) async {
    final nameController = TextEditingController(text: station.name);
    final latController = TextEditingController(text: station.lat.toString());
    final lngController = TextEditingController(text: station.lng.toString());
    final fuelController = TextEditingController(text: station.fuel);
    final hoursController = TextEditingController(text: station.hours);
    final brandController = TextEditingController(text: station.brand ?? '');
    final phoneController = TextEditingController(text: station.phone ?? '');

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier la station'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom de la station',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: latController,
                      decoration: const InputDecoration(
                        labelText: 'Latitude',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: lngController,
                      decoration: const InputDecoration(
                        labelText: 'Longitude',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: fuelController,
                decoration: const InputDecoration(
                  labelText: 'Carburants',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: hoursController,
                decoration: const InputDecoration(
                  labelText: 'Horaires',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(
                  labelText: 'Téléphone (optionnel)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: brandController,
                decoration: const InputDecoration(
                  labelText: 'Marque',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Enregistrer'),
          ),
        ],
      ),
    );

    if (result == true && station.id != null) {
      try {
        final updatedData = {
          'name': nameController.text.trim(),
          'lat': double.tryParse(latController.text.trim()) ?? station.lat,
          'lng': double.tryParse(lngController.text.trim()) ?? station.lng,
          'fuel': fuelController.text.trim(),
          'hours': hoursController.text.trim(),
          'brand': brandController.text.trim().isEmpty
              ? null
              : brandController.text.trim(),
          'phone': phoneController.text.trim().isEmpty
              ? null
              : phoneController.text.trim(),
        };

        await ref
            .read(stationsCrudProvider.notifier)
            .updateStation(station.id!, updatedData);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Station modifiée avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('❌ Erreur: $e')),
          );
        }
      }
    }

    nameController.dispose();
    latController.dispose();
    lngController.dispose();
    fuelController.dispose();
    hoursController.dispose();
    brandController.dispose();
    phoneController.dispose();
  }

  Future<void> _deleteStation(Station station) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Voulez-vous vraiment supprimer cette station ?'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.withAlpha(26),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.withAlpha(77)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    station.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    station.fuel,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '⚠️ Cette action est irréversible !',
              style: TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true && station.id != null) {
      try {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );

        await ref
            .read(stationsCrudProvider.notifier)
            .deleteStation(station.id!);

        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Station supprimée avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Erreur: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}
