import 'package:flutter/material.dart';
import 'package:nervous_system/screens/home_screen.dart';

void main() {
  runApp(const NervousSystemApp());
}

class NervousSystemApp extends StatelessWidget {
  const NervousSystemApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Aether Nervous System',
      theme: ThemeData.dark(useMaterial3: true).copyWith(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
