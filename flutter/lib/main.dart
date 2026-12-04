import 'package:flutter/material.dart';
import 'config/app_theme.dart';
import 'services/api_service.dart';
import 'screens/auth/welcome_screen.dart';
import 'screens/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final loggedIn = await ApiService.isLoggedIn();
  runApp(FindItApp(isLoggedIn: loggedIn));
}

class FindItApp extends StatelessWidget {
  final bool isLoggedIn;

  const FindItApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FindIt',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: isLoggedIn ? const MainNavigationScreen() : const WelcomeScreen(),
    );
  }
}
