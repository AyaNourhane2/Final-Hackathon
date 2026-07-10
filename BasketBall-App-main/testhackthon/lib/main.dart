// lib/main.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '/pages/exercises_page.dart';
import '/pages/home_page.dart';
import '/pages/tests_screen.dart';
import '/pages/progress_screen.dart';
import '/pages/profile_screen.dart';
import '/pages/CoachHomePage.dart';
import '/pages/login_page.dart';
import '/pages/starter_page.dart';
import '/pages/admin_page.dart'; // Ajouter cette ligne
import 'services/auth_service.dart';

void main() {
  runApp(const HoopFlowApp());
}

class HoopFlowApp extends StatelessWidget {
  const HoopFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'HoopFlow',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF140F0B),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF5722),
          surface: Color(0xFF1F1814),
        ),
      ),
      home: const AuthWrapper(),
      routes: {
        '/login': (context) => const LoginPage(),
        '/starter': (context) => const StarterPage(),
        '/home': (context) => const MainNavigationController(),
        '/coach': (context) => const CoachHomePage(),
        '/admin': (context) => const AdminDashboardScreen(), // Ajouter cette ligne
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final AuthService _authService = AuthService();
  bool _isLoading = true;
  bool _isLoggedIn = false;
  String _userRole = 'player';

  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  Future<void> _checkAuth() async {
    final isLoggedIn = await _authService.isLoggedIn();
    final role = await _authService.getUserRole() ?? 'player';

    setState(() {
      _isLoggedIn = isLoggedIn;
      _userRole = role;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF140F0B),
        body: Center(
          child: CircularProgressIndicator(
            color: Color(0xFFFF5722),
          ),
        ),
      );
    }

    if (_isLoggedIn) {
      if (_userRole == 'admin') {
        // Rediriger vers la page admin
        return const AdminDashboardScreen();
      } else if (_userRole == 'coach') {
        return const CoachHomePage();
      } else {
        return const MainNavigationController();
      }
    }

    return const StarterPage();
  }
}