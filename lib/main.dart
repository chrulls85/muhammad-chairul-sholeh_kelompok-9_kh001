import 'package:flutter/material.dart';
import 'kartu_mahasiswa.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aplikasi Kartu Mahasiswa',
      theme: ThemeData(
        useMaterial3: true,
      ),
      home: Scaffold(
        backgroundColor: const Color(0xFFE8EEF5),
        body: const Center(
          child: KartuMahasiswa(
            nama: 'Muhammad Chairul Sholeh',
            nim: '20240801211',
            programStudi: 'Teknik Informatika',
          ),
        ),
      ),
    );
  }
}