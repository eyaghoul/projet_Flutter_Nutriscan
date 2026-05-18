import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import '../core/app_theme.dart';

class HealthInfoPage extends StatelessWidget {
  const HealthInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.beigeBg,
      appBar: AppBar(
        backgroundColor: AppTheme.beigeBg,
        elevation: 0,
        title: const Text('Health Info', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryGreen)),
        leading: IconButton(icon: const Icon(Iconsax.arrow_left, color: AppTheme.primaryGreen), onPressed: () => Navigator.pop(context)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Common Allergens', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildItem('Milk & Lactose', 'Causes digestive issues', AppTheme.dangerRed),
            _buildItem('Peanuts & Nuts', 'Severe allergic reactions', AppTheme.dangerRed),
            _buildItem('Gluten', 'Problematic for celiac disease', AppTheme.warningAmber),
            _buildItem('Soy', 'Common in processed foods', AppTheme.warningAmber),
            const SizedBox(height: 24),
            const Text('Harmful Additives', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildItem('E102 (Tartrazine)', 'Yellow dye - linked to hyperactivity', AppTheme.dangerRed),
            _buildItem('E129 (Allura Red)', 'Red dye - behavioral issues', AppTheme.dangerRed),
            _buildItem('E250 (Sodium Nitrite)', 'Preservative - potentially harmful', AppTheme.dangerRed),
            _buildItem('E621 (MSG)', 'Flavor enhancer - may cause headaches', AppTheme.warningAmber),
          ],
        ),
      ),
    );
  }

  Widget _buildItem(String title, String desc, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          Container(width: 4, height: 40, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text(desc, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }
}