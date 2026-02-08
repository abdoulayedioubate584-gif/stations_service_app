import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/services.dart'; // Pour copier dans le presse-papier

class UserListScreen extends StatelessWidget {
  const UserListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Utilisateurs & Gérants"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // On récupère la collection 'users'
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Aucun utilisateur trouvé"));
          }

          return ListView.separated(
            itemCount: snapshot.data!.docs.length, //Nombre d'utilisateurs
            separatorBuilder: (context, index) => const Divider(height: 1),
            itemBuilder: (context, index) {
              var userData =
                  snapshot.data!.docs[index].data() as Map<String, dynamic>;
              String uid = snapshot.data!.docs[index].id;
              String role = userData['role'] ?? 'user';
              String email = userData['email'] ?? 'Pas d\'email';
              String name = userData['displayName'] ?? 'Anonyme';

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: _getRoleColor(role).withAlpha(51),
                  child: Icon(Icons.person, color: _getRoleColor(role)),
                ),
                title: Text(name,
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(email),
                    Text("ID: $uid",
                        style:
                            const TextStyle(fontSize: 10, color: Colors.grey)),
                  ],
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.copy, size: 20),
                  tooltip: "Copier l'UID",
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: uid));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text("✅ UID copié !"),
                          duration: Duration(seconds: 1)),
                    );
                  },
                ),
                isThreeLine: true,
              );
            },
          );
        },
      ),
    );
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'admin':
        return Colors.red;
      case 'station':
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }
}
