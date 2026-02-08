import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

/// Écran de diagnostic pour identifier tous les problèmes
class DiagnosticScreen extends StatefulWidget {
  const DiagnosticScreen({Key? key}) : super(key: key);

  @override
  State<DiagnosticScreen> createState() => _DiagnosticScreenState();
}

class _DiagnosticScreenState extends State<DiagnosticScreen> {
  Map<String, dynamic> _diagnosticResults = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _runDiagnostic();
  }

  Future<void> _runDiagnostic() async {
    setState(() => _isLoading = true);

    final results = <String, dynamic>{};

    try {
      // 1. Vérifier Firebase Auth
      final user = FirebaseAuth.instance.currentUser;
      results['auth_connected'] = user != null;
      results['user_email'] = user?.email ?? 'Non connecté';
      results['user_uid'] = user?.uid ?? 'N/A';

      // 2. Vérifier le rôle dans Firestore
      if (user != null) {
        try {
          final userDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .get();

          results['user_doc_exists'] = userDoc.exists;
          results['user_role'] = userDoc.data()?['role'] ?? 'AUCUN RÔLE';
          results['user_data'] = userDoc.data()?.toString() ?? 'Pas de données';
        } catch (e) {
          results['user_role_error'] = e.toString();
        }
      }

      // 3. Vérifier les collections Firestore
      try {
        final stationsSnapshot = await FirebaseFirestore.instance
            .collection('stations')
            .limit(5)
            .get();
        results['stations_count'] = stationsSnapshot.docs.length;
        results['stations_collection_exists'] = true;
      } catch (e) {
        results['stations_error'] = e.toString();
      }

      // 4. Vérifier les permissions
      try {
        // Test d'écriture
        await FirebaseFirestore.instance
            .collection('test_permissions')
            .add({'test': true, 'timestamp': FieldValue.serverTimestamp()});
        results['write_permission'] = 'OK';
      } catch (e) {
        results['write_permission'] = 'ERREUR: ${e.toString()}';
      }
    } catch (e) {
      results['global_error'] = e.toString();
    }

    setState(() {
      _diagnosticResults = results;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnostic Système'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _runDiagnostic,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Résumé rapide
                _buildSummaryCard(),
                const SizedBox(height: 16),

                // Détails
                _buildSectionTitle('🔐 Authentification'),
                _buildResultCard(
                    'Connecté', _diagnosticResults['auth_connected']),
                _buildResultCard('Email', _diagnosticResults['user_email']),
                _buildResultCard('UID', _diagnosticResults['user_uid']),

                const SizedBox(height: 16),
                _buildSectionTitle('👤 Profil Utilisateur'),
                _buildResultCard(
                    'Document existe', _diagnosticResults['user_doc_exists']),
                _buildResultCard('Rôle actuel', _diagnosticResults['user_role'],
                    isImportant: true),
                _buildResultCard(
                    'Données complètes', _diagnosticResults['user_data']),

                const SizedBox(height: 16),
                _buildSectionTitle('🗄️ Base de données'),
                _buildResultCard('Collection stations',
                    _diagnosticResults['stations_collection_exists']),
                _buildResultCard(
                    'Nombre de stations', _diagnosticResults['stations_count']),
                _buildResultCard('Permission écriture',
                    _diagnosticResults['write_permission']),

                const SizedBox(height: 24),

                // Actions rapides
                _buildQuickActions(),
              ],
            ),
    );
  }

  Widget _buildSummaryCard() {
    final role = _diagnosticResults['user_role'] ?? 'NON DÉFINI';
    final isConnected = _diagnosticResults['auth_connected'] ?? false;

    Color cardColor;
    IconData icon;
    String message;

    if (!isConnected) {
      cardColor = Colors.red;
      icon = Icons.error;
      message = 'Non connecté';
    } else if (role == 'admin' || role == 'super_admin') {
      cardColor = Colors.green;
      icon = Icons.verified_user;
      message = 'Administrateur';
    } else if (role == 'station') {
      cardColor = Colors.blue;
      icon = Icons.local_gas_station;
      message = 'Station-service';
    } else if (role == 'user') {
      cardColor = Colors.orange;
      icon = Icons.person;
      message = 'Utilisateur';
    } else {
      cardColor = Colors.grey;
      icon = Icons.help;
      message = 'Rôle non défini';
    }

    return Card(
      color: cardColor.withAlpha(26),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 48, color: cardColor),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: cardColor,
                    ),
                  ),
                  Text(
                    _diagnosticResults['user_email'] ?? 'N/A',
                    style: const TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildResultCard(String label, dynamic value,
      {bool isImportant = false}) {
    return Card(
      child: ListTile(
        title: Text(label),
        subtitle: Text(
          value?.toString() ?? 'N/A',
          style: TextStyle(
            fontWeight: isImportant ? FontWeight.bold : FontWeight.normal,
            color: isImportant ? Colors.blue : null,
            fontSize: isImportant ? 16 : 14,
          ),
        ),
        trailing: _getStatusIcon(value),
      ),
    );
  }

  Widget? _getStatusIcon(dynamic value) {
    if (value == true || value == 'OK') {
      return const Icon(Icons.check_circle, color: Colors.green);
    } else if (value == false) {
      return const Icon(Icons.cancel, color: Colors.red);
    } else if (value?.toString().contains('ERREUR') ?? false) {
      return const Icon(Icons.error, color: Colors.red);
    }
    return null;
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '⚡ Actions rapides',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: _fixUserRole,
          icon: const Icon(Icons.build),
          label: const Text('Définir mon rôle comme ADMIN'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: _createUserDocument,
          icon: const Icon(Icons.person_add),
          label: const Text('Créer mon document utilisateur'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: _testNavigation,
          icon: const Icon(Icons.navigation),
          label: const Text('Tester navigation vers Admin'),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
        ),
      ],
    );
  }

  Future<void> _fixUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('Erreur: Non connecté');
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'email': user.email,
        'displayName': user.displayName ?? 'Admin',
        'role': 'admin',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      _showMessage('✅ Rôle défini comme ADMIN !');
      await Future.delayed(const Duration(seconds: 1));
      _runDiagnostic();
    } catch (e) {
      _showMessage('❌ Erreur: $e');
    }
  }

  Future<void> _createUserDocument() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage('Erreur: Non connecté');
      return;
    }

    try {
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'email': user.email,
        'displayName': user.displayName ?? 'Utilisateur',
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
      });

      _showMessage('✅ Document utilisateur créé !');
      await Future.delayed(const Duration(seconds: 1));
      _runDiagnostic();
    } catch (e) {
      _showMessage('❌ Erreur: $e');
    }
  }

  Future<void> _testNavigation() async {
    try {
      Navigator.pushNamed(context, '/admin');
    } catch (e) {
      _showMessage('❌ Erreur navigation: $e');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
