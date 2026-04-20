import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hr_client/hr_client.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/admin_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';

late final Client client;

Map<String, dynamic>? currentUser;
String? authToken;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  client = Client('http://localhost:8080/');

  // Restore session from SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  final storedUser = prefs.getString('currentUser');
  final storedToken = prefs.getString('authToken');
  if (storedUser != null && storedToken != null) {
    currentUser = jsonDecode(storedUser) as Map<String, dynamic>;
    authToken = storedToken;
  }

  runApp(const HRApp());
}

class HRApp extends StatelessWidget {
  const HRApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nusantara HR System',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      initialRoute: _getInitialRoute(),
      routes: {
        '/login': (context) => const LoginScreen(),
        '/register': (context) => const RegisterScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/admin': (context) => const AdminScreen(),
      },
    );
  }

  String _getInitialRoute() {
    if (currentUser == null || authToken == null) {
      return '/login';
    }
    final role = currentUser!['role'] as String? ?? 'employee';
    if (role == 'admin' || role == 'manager') {
      return '/admin';
    }
    return '/dashboard';
  }
}
