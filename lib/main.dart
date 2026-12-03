import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'View/home/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (e) {
    debugPrint('Firebase init notice: $e');
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Home Rental App',
      theme: ThemeData(
        fontFamily: 'Battambang',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF163A35),
          primary: const Color(0xFF163A35),
        ),
        scaffoldBackgroundColor: const Color(0xFFF9F9F7),
        useMaterial3: true,
      ),
      home: const MainNavigationScreen(),
    );
  }
}
