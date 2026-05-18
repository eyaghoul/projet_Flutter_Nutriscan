import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../core/app_theme.dart';

class HealthTipsPage extends StatelessWidget {
  const HealthTipsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tips = [
      {"icon": Iconsax.moon, "title": "Sleep", "desc": "Get 7-9 hours of quality sleep daily"},
      {"icon": Iconsax.heart, "title": "Meditation", "desc": "Practice mindfulness for mental clarity"},
      {"icon": Iconsax.heart_add, "title": "Medication", "desc": "Take prescribed medications on time"},
      {"icon": Iconsax.activity, "title": "Exercise", "desc": "Move for 30 minutes every day"},
      {"icon": Iconsax.people, "title": "Support", "desc": "Connect with friends and family"},
      {"icon": Iconsax.cup, "title": "Diet", "desc": "Eat balanced meals with whole foods"},
    ];

    return Scaffold(
      backgroundColor: AppTheme.beigeBg,
      appBar: AppBar(
        backgroundColor: AppTheme.beigeBg,
        elevation: 0,
        title: const Text('Health Tips', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)),
        leading: IconButton(icon: const Icon(Iconsax.arrow_left, color: AppTheme.primaryGreen), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: tips.map((tip) => _buildTipCard(tip)).toList(),
        ),
      ),
    );
  }

  Widget _buildTipCard(Map<String, dynamic> tip) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppTheme.primaryGreen.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
            child: Icon(tip['icon'], color: AppTheme.primaryGreen, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tip['title'], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(tip['desc'], style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
