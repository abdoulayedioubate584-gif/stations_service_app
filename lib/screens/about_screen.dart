import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_colors.dart';
import '../config/app_config.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('À Propos'),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // App Logo & Name
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 100,
                      height: 100,
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.local_gas_station,
                        color: Colors.white,
                        size: 50,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Stations Guinée',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'v${AppConfig.appVersion}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Description
              _buildSection(
                'À Propos de l\'Application',
                'Stations Guinée est une application mobile qui vous aide à '
                    'localiser rapidement les stations les plus proches de votre position en Guinée. '
                    'Avec une interface intuitive et une carte interactive, trouvez les meilleures options de carburant.',
              ),
              const SizedBox(height: 24),

              // Features
              _buildSectionTitle('Fonctionnalités'),
              const SizedBox(height: 12),
              _buildFeatureItem(
                Icons.map,
                'Carte Interactive',
                'Visualisez les stations autour de vous en temps réel',
              ),
              _buildFeatureItem(
                Icons.favorite,
                'Favoris',
                'Marquez vos stations préférées pour un accès rapide',
              ),
              _buildFeatureItem(
                Icons.search,
                'Recherche Avancée',
                'Filtrez par type de carburant et localisation',
              ),
              _buildFeatureItem(
                Icons.directions,
                'Directions',
                'Obtenez facilement les directions vers les stations',
              ),
              const SizedBox(height: 24),

              // Technology Stack
              _buildSectionTitle('Technologies Utilisées'),
              const SizedBox(height: 12),
              _buildTechItem('Flutter 3.3.0+', 'Framework UI'),
              _buildTechItem('Dart', 'Langage de programmation'),
              _buildTechItem('Riverpod', 'Gestion d\'état'),
              _buildTechItem('Google Maps', 'Service de cartographie'),
              _buildTechItem('SharedPreferences', 'Stockage local'),
              const SizedBox(height: 24),

              // Developer Info
              _buildSectionTitle('Développeur'),
              const SizedBox(height: 12),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.person,
                              color: Colors.white,
                              size: 30,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Abdoulaye Dioubate',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Développeur Mobile Flutter',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Divider(color: Colors.grey[300]),
                      const SizedBox(height: 12),
                      _buildContactRow(
                        Icons.email,
                        'Email',
                        'abdoulayedioubate584@gmail.com',
                        () => _launchEmail('abdoulayedioubate584@gmail.com'),
                      ),
                      const SizedBox(height: 12),
                      _buildContactRow(
                        Icons.language,
                        'Portefeuille',
                        'En développement',
                        null,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Contact & Links
              _buildSectionTitle('Nous Contacter'),
              const SizedBox(height: 12),
              _buildContactItemTap(
                Icons.email,
                'Email',
                'Envoyez-moi un email',
                () => _launchEmail('abdoulayedioubate584@gmail.com'),
              ),
              _buildContactItemTap(
                Icons.share,
                'Partager l\'App',
                'Recommandez à vos amis',
                () => _shareApp(),
              ),
              const SizedBox(height: 12),
              _buildContactItemTap(
                Icons.message,
                'WhatsApp',
                'Discuter sur WhatsApp',
                () => _launch('https://wa.me/625166573'),
              ),
              const SizedBox(height: 32),
              _buildContactItemTap(
                Icons.phone, // icône correcte
                'Numéro', // texte plus clair
                'Contacter-moi sur mon numéro',
                () => _launch('tel:625166573'), // numéro sous forme de chaîne
              ),

              // License
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withAlpha(26),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Licence',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Cette application est distribuée sous licence MIT. '
                      'Les données des stations sont fournies à titre informatif.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Version Info
              Center(
                child: Column(
                  children: [
                    Text(
                      'Stations Guinée v${AppConfig.appVersion}',
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '© 2025-2026 Tous droits réservés',
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[700],
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildFeatureItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(26),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTechItem(String tech, String category) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: AppColors.success,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tech,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                Chip(
                  label: Text(
                    category,
                    style: const TextStyle(fontSize: 12),
                  ),
                  backgroundColor: AppColors.secondary.withAlpha(51),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow(
    IconData icon,
    String label,
    String value,
    VoidCallback? onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.primary.withAlpha(26),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null)
            Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey[400]),
        ],
      ),
    );
  }

  Widget _buildContactItemTap(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.primary.withAlpha(77)),
          borderRadius: BorderRadius.circular(12),
          color: AppColors.primary.withAlpha(13),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios,
                      size: 16, color: AppColors.primary.withAlpha(153)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _launchEmail(String email) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: email,
      query: 'subject=Contact Stations Guinée App',
    );
    try {
      if (await canLaunchUrl(emailLaunchUri)) {
        await launchUrl(emailLaunchUri);
      }
    } catch (e) {
      debugPrint('Erreur lors de l\'ouverture de l\'email: $e');
    }
  }

  Future<void> _launch(String url) async {
    try {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        debugPrint('Impossible de lancer $url');
      }
    } catch (e) {
      debugPrint('Erreur lors du lancement de $url: $e');
    }
  }

  void _shareApp() {
    final text = 'Découvrez l\'app "Stations Guinée" pour trouver les '
        'stations-essence les plus proches de vous en Guinée! 🚗⛽\n\n'
        'Développée par Abdoulaye Dioubate';
    // Pour une implémentation complète, vous pouvez utiliser le package "share"
    debugPrint('Partager: $text');
  }
}
