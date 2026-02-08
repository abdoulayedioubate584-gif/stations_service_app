import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/firebase_service.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (FirebaseAuthService.isConfigured()) {
      return Scaffold(
        appBar: AppBar(title: const Text('Notifications')),
        body: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('notifications')
              .orderBy('createdAt', descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final docs = snapshot.data?.docs ?? [];
            if (docs.isEmpty) return const Center(child: Text('Aucune notification'));
            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (ctx, i) {
                final d = docs[i].data() as Map<String, dynamic>;
                final type = d['type'] ?? '';
                final subtitle = type == 'fuel_update'
                    ? (d['stationName'] ?? '') + ' - ' + ((d['hasFuel'] ?? false) ? 'A du carburant' : 'Pas de carburant')
                    : (d['displayName'] ?? '');
                return ListTile(
                  title: Text(type),
                  subtitle: Text(subtitle),
                  trailing: Text(d['createdAt']?.toString() ?? ''),
                );
              },
            );
          },
        ),
      );
    }

    // Mock mode
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications (demo)')),
      body: FutureBuilder<List<dynamic>>(
        future: _loadMockNotifs(),
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          final list = snap.data ?? [];
          if (list.isEmpty) return const Center(child: Text('Aucune notification'));
          return ListView.builder(
            itemCount: list.length,
            itemBuilder: (ctx, i) {
              final n = list[i] as Map<String, dynamic>;
              final type = n['type'] ?? '';
              final subtitle = type == 'fuel_update'
                  ? (n['stationName'] ?? '') + ' - ' + ((n['hasFuel'] ?? false) ? 'A du carburant' : 'Pas de carburant')
                  : (n['displayName'] ?? '');
              return ListTile(
                title: Text(type),
                subtitle: Text(subtitle),
                trailing: Text(n['createdAt'] ?? ''),
              );
            },
          );
        },
      ),
    );
  }

  Future<List<dynamic>> _loadMockNotifs() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('mock_notifications') ?? '[]';
    return json.decode(raw) as List<dynamic>;
  }
}
