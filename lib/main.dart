import 'package:flutter/material.dart';

import 'splash_screen.dart';
import 'screens/role_selection_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ServyTime',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4F46E5),
          brightness: Brightness.dark,
          surface: const Color(0xFF263B59),
        ),
        scaffoldBackgroundColor: const Color(0xFF171C27),
      ),
      routes: {
        '/roles': (context) => const RoleSelectionScreen(),
      },
      home: const SplashScreen(),
    );
  }
}
