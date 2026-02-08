import 'package:flutter/material.dart';

/// Palette de couleurs professionnelle pour Stations Guinée
class AppColors {
  // Couleurs primaires
  static const Color primary = Color(0xFF00A651); // Bleu professionnel
  static const Color primaryLight = Color(0xFF2ECC71);
  static const Color primaryDark = Color(0xFF007A3D);

  // Couleurs secondaires
  static const Color secondary = Color(0xFFFF6B35); // Orange (carburant)
  static const Color secondaryLight = Color(0xFFFF9D6D);
  static const Color secondaryDark = Color(0xFFE64C00);

  // Couleurs de feedback
  static const Color success = Color(0xFF00B894); // Vert
  static const Color warning = Color(0xFFFFA500); // Orange alerte
  static const Color error = Color(0xFFFF6B6B); // Rouge erreur
  static const Color info = Color(0xFF4A90E2); // Bleu info

  // Couleurs de background
  static const Color background = Color(0xFFFAFAFA); // Gris très clair
  static const Color surface = Color(0xFFFFFFFF); // Blanc pur
  static const Color surfaceVariant = Color(0xFFF5F5F5);

  // Couleurs texte
  static const Color textPrimary = Color(0xFF1A1A1A); // Noir profond
  static const Color textSecondary = Color(0xFF666666); // Gris moyen
  static const Color textTertiary = Color(0xFFA0A0A0); // Gris clair
  static const Color textHint = Color(0xFFBDBDBD); // Gris très clair

  // Couleurs des marques de carburant
  static const Color brandTotal = Color(0xFFFF6600); // Orange
  static const Color brandShell = Color(0xFFFFD700); // Jaune
  static const Color brandOilibya = Color(0xFF1E90FF); // Bleu
  static const Color brandTexaco = Color(0xFFDC143C); // Crimson
  static const Color brandSonap = Color(0xFF228B22); // Vert forestier

  // Couleurs utilitaires
  static const Color divider = Color(0xFFE0E0E0);
  static const Color disabled = Color(0xFFE8E8E8);
  static const Color overlay = Color(0xFF000000); // Pour modales

  // Gradient primaire
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Gradient secondary
  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, secondaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Obtenir la couleur de marque
  static Color getBrandColor(String stationName) {
    final name = stationName.toLowerCase();
    if (name.contains('total')) return brandTotal;
    if (name.contains('shell')) return brandShell;
    if (name.contains('oilibya')) return brandOilibya;
    if (name.contains('texaco')) return brandTexaco;
    if (name.contains('sonap')) return brandSonap;
    return primary;
  }

  /// Couleur avec opacité
  static Color withOpacity(Color color, double opacity) {
    final alpha = (opacity * 255).round().clamp(0, 255);
    return color.withAlpha(alpha);
  }

  /// Mélanger deux couleurs
  static Color blend(Color color1, Color color2, double ratio) {
    return Color.lerp(color1, color2, ratio) ?? color1;
  }
}
