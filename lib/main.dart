import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'config/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/station_status_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/add_station_screen.dart';
import 'screens/admin_dashboard_screen.dart';
import 'screens/station_details_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/diagnostic_screen.dart';
import 'screens/about_screen.dart';
import 'screens/trip_history_screen.dart';
import 'models/station.dart';
import 'services/user_role_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // TEST DIAGNOSTIC
  try {
    final prefs = await SharedPreferences.getInstance();
    final role = prefs.getString('demo_user_role');
    debugPrint('🔍 DÉMARRAGE APP - Rôle sauvegardé: $role');
  } catch (e) {
    debugPrint('⚠️ Erreur lecture rôle: $e');
  }

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('✅ Firebase initialisé avec succès');
  } catch (e) {
    debugPrint('⚠️ Firebase non configuré, mode démo activé: $e');
  }

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Stations Guinée',
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const SplashScreen(),
        '/home': (context) => const HomeScreen(),
        '/auth': (context) => const AuthScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/profile': (context) => const ProfileScreen(),
        '/favorites': (context) => const FavoritesScreen(),
        '/diagnostic': (context) => const DiagnosticScreen(),
        '/about': (context) => const AboutScreen(),
        '/trip-history': (context) => const TripHistoryScreen(),
        '/station-status': (context) => RoleProtectedRoute(
              allowedRoles: const ['admin', 'super_admin', 'station'],
              redirectRoute: '/home',
              child: const StationStatusScreen(),
            ),
        '/add-station': (context) => RoleProtectedRoute(
              allowedRoles: const ['admin', 'super_admin'],
              redirectRoute: '/home',
              child: const AddStationScreen(),
            ),
        '/admin': (context) => RoleProtectedRoute(
              allowedRoles: const ['admin', 'super_admin'],
              redirectRoute: '/home',
              child: const AdminDashboardScreen(),
            ),
      },
      onGenerateRoute: (settings) {
        if (settings.name == '/station-details') {
          final station = settings.arguments as Station;
          return MaterialPageRoute(
            builder: (context) => StationDetailsScreen(station: station),
          );
        }
        return null;
      },
    );
  }
}
