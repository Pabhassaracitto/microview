import 'package:flutter/material.dart';
import 'package:microview/presentation/screens/custom/custom_bit_screen.dart';
import 'package:microview/presentation/screens/home/home_screen.dart';
import 'package:microview/presentation/screens/intelligence/intelligence_screen.dart';
import 'package:microview/presentation/screens/problem_solving/problem_solving_screen.dart';
import 'package:microview/presentation/screens/schedule/schedule_screen.dart';
import 'package:microview/presentation/screens/session/session_screen.dart';
import 'package:microview/presentation/screens/settings/settings_screen.dart';

class MicroView extends StatelessWidget {
  const MicroView({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MicroView',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4CAF50),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.white,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/custom-bit': (context) => const CustomBitScreen(),
        '/session': (context) => const SessionScreen(),
        '/schedule': (context) => const ScheduleScreen(),
        '/intelligence': (context) => const IntelligenceScreen(),
        // PACK-24 — CẦN GATEWAY: route Problem Solving Mode (PRD 5).
        '/problem-solving': (context) => const ProblemSolvingScreen(),
        // PACK-37 — CẦN GATEWAY: route màn Cài đặt phụ huynh (SETT-037).
        '/settings': (context) => const SettingsScreen(),
      },
    );
  }
}
