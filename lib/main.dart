import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'screens/auth_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
        primarySwatch: MaterialColor(0xFF76D2DB, const {
          50: Color(0xFFF0FCFF),
          100: Color(0xFFCDEAF1),
          200: Color(0xFFA8DDE3),
          300: Color(0xFF7FCAD5),
          400: Color(0xFF4EBAC8),
          500: Color(0xFF76D2DB),
          600: Color(0xFF5AB8C9),
          700: Color(0xFF419DB6),
          800: Color(0xFF2D829F),
          900: Color(0xFF186883),
        }),
        primaryColor: const Color(0xFF76D2DB),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF76D2DB),
          surface: const Color(0xFFF7F6E5),
          error: const Color(0xFFDA4848),
        ).copyWith(
          secondary: const Color(0xFFDA4848),
          tertiary: const Color(0xFF36064D),
          surfaceVariant: const Color(0xFFF7F6E5),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF76D2DB),
          foregroundColor: Color(0xFF36064D),
          elevation: 4,
          centerTitle: true,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
          ),
        ),
        navigationBarTheme: NavigationBarThemeData(
          backgroundColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          indicatorColor: Colors.transparent,
          labelTextStyle: MaterialStateProperty.all(
            const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
          iconTheme: MaterialStateProperty.all(
            const IconThemeData(size: 28, color: Color(0xFF76D2DB)),
          ),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        ),
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFDA4848),
          foregroundColor: Colors.white,
          shape: CircleBorder(),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF76D2DB),
            foregroundColor: const Color(0xFF36064D),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        chipTheme: ChipThemeData(
          backgroundColor: const Color(0xFFC0B87A).withValues(alpha: 0.3), // Beige doré transparent
          labelStyle: const TextStyle(color: Color(0xFF36064D)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFFF7F6E5),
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
