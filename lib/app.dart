import 'package:flutter/material.dart';
import 'package:microview/presentation/screens/home/home_screen.dart';
import 'package:microview/presentation/screens/session/session_screen.dart';

class MicroViewApp extends StatelessWidget {
  const MicroViewApp({super.key});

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
        '/session': (context) => const SessionScreen(),
      },
    );
  }
}
