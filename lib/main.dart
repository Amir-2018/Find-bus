import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const BusTrackerApp());
}

class BusTrackerApp extends StatelessWidget {
  const BusTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Suivi des Bus Tunisie',
      theme: ThemeData(
        primarySwatch: Colors.green,
        primaryColor: const Color(0xFF005F02), // Vert foncé principal
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF005F02),
          primary: const Color(0xFF005F02), // Vert foncé
          secondary: const Color(0xFF427A43), // Vert moyen
          tertiary: const Color(0xFFC0B87A), // Beige doré
          surface: const Color(0xFFF2E3BB), // Beige clair
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: const Color(0xFF005F02),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF005F02), // Vert foncé
          foregroundColor: Colors.white,
          elevation: 4,
          centerTitle: true,
        ),
        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: Color(0xFF427A43), // Vert moyen
          selectedItemColor: Color(0xFFF2E3BB), // Beige clair
          unselectedItemColor: Color(0xFFC0B87A), // Beige doré
          elevation: 8,
          type: BottomNavigationBarType.fixed,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFC0B87A), // Beige doré
          foregroundColor: Color(0xFF005F02), // Vert foncé
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF005F02), // Vert foncé
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: const Color(0xFFC0B87A).withValues(alpha: 0.3), // Beige doré transparent
          labelStyle: const TextStyle(color: Color(0xFF005F02)), // Vert foncé
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFFF2E3BB), // Beige clair
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const SplashScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
