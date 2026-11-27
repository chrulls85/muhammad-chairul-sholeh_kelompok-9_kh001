import 'package:flutter/material.dart';
import 'constrants/colors.dart';

import 'theme/app_theme.dart';
import 'widgets/buttons.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text(
          'Design System Demo',
          style: TextStyle(color: AppColors.secondary),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Universitas Esa Unggul',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.tertiary,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tekan tombol di bawah untuk melihat repository chrulls85',
              style: TextStyle(
                color: AppColors.tertiary,
              ),
            ),
            const SizedBox(height: 24),
            AppButton(
              label: 'Buka Repository',
              icon: Icons.location_on,
              url: 'https://github.com/chrulls85/muhammad-chairul-sholeh_kelompok-9_kh001',
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Tes Tombol',
              icon: Icons.touch_app,
              url: 'https://github.com/chrulls85/muhammad-chairul-sholeh_kelompok-9_kh001',
              onPressed: () {
                debugPrint('Tombol berhasil ditekan!');
              },
            ),
          ],
        ),
      ),
    );
  }
}