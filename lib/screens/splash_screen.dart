import 'package:flutter/material.dart';
import '../config/app_colors.dart';
import '../services/firebase_service.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    // On attend juste l'animation
    await Future.delayed(const Duration(milliseconds: 2000));
    if (!mounted) return;

    // Navigation directe basée sur la connexion réelle
    final isLoggedIn = await FirebaseAuthService.isLoggedIn();
    Navigator.of(context).pushReplacementNamed(
      isLoggedIn ? '/home' : '/auth',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: const Icon(Icons.local_gas_station,
                size: 90, color: Colors.white),
          ),
        ),
      ),
    );
  }
}
