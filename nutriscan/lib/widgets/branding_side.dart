import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/app_theme.dart';

class BrandingSide extends StatelessWidget {
  const BrandingSide({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: 1,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [AppTheme.primaryGreen, AppTheme.pastelGreen],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/logo.png',
                height: 250,
              ).animate().scale(duration: 600.ms, curve: Curves.elasticOut),
              const SizedBox(height: 24),
              const Text(
                "NutriScan AI",
                style: TextStyle(
                  color: AppTheme.beigeBg,
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                ),
              ).animate().fadeIn(duration: 800.ms).slideY(begin: 0.2),
              const SizedBox(height: 12),
              const Text(
                "Your pocket companion for food safety.",
                style: TextStyle(color: AppTheme.beigeBg, fontSize: 18),
              ).animate().fadeIn(delay: 300.ms),
            ],
          ),
        ),
      ),
    );
  }
}
