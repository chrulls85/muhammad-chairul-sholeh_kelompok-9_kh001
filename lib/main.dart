import 'package:flutter/material.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const PraktikumCrudApp());
}

class PraktikumCrudApp extends StatelessWidget {
  const PraktikumCrudApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Praktikum User & Admin CRUD',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}