import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import '../provider/scanner_provider.dart';
import '../models/scan_result.dart';
import '../core/app_theme.dart';

class ScannerAnalysisResults extends ConsumerWidget {
  final ScanResult result;

  const ScannerAnalysisResults({super.key, required this.result});

  Color _getRiskColor(String risk) {
    switch (risk.toLowerCase()) {
      case "high":
        return AppTheme.dangerRed;
      case "medium":
        return AppTheme.warningAmber;
      default:
        return AppTheme.primaryGreen;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _getRiskColor(result.riskLevel);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        _buildRiskHeader(result.riskLevel, color),
        const SizedBox(height: 24),
        _buildSectionTitle("Allergens Detected (${result.allergens.length})"),
        const SizedBox(height: 8),
        _buildAllergenList(result.allergens),
        const SizedBox(height: 24),
        _buildSectionTitle("Additives Found (${result.additives.length})"),
        const SizedBox(height: 8),
        _buildAdditiveList(result.additives),
        const SizedBox(height: 32),
        ElevatedButton.icon(
          onPressed: () => ref.read(scannerProvider.notifier).reset(),
          icon: const Icon(Iconsax.refresh),
          label: const Text("Scan Another Image"),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
          ),
        ),
      ],
    ).animate().fadeIn().slideY(begin: 0.1);
  }

  Widget _buildRiskHeader(String risk, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Iconsax.shield_tick, color: Colors.white, size: 32),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Health Risk Level", style: TextStyle(color: Colors.white70, fontSize: 12)),
              Text(
                risk.toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));
  }

  Widget _buildAllergenList(List<Allergen> allergens) {
    if (allergens.isEmpty) return const Text("No common allergens detected.", style: TextStyle(color: Colors.grey));
    
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: allergens.map((a) => Chip(
        label: Text(a.label),
        backgroundColor: _getRiskColor(a.level).withValues(alpha: 0.2),
        side: BorderSide(color: _getRiskColor(a.level).withValues(alpha: 0.5)),
        avatar: Icon(Iconsax.warning_2, size: 16, color: _getRiskColor(a.level)),
      )).toList(),
    );
  }

  Widget _buildAdditiveList(List<Additive> additives) {
    if (additives.isEmpty) return const Text("No dangerous additives found.", style: TextStyle(color: Colors.grey));
    
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: additives.length,
      separatorBuilder: (context, index) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final ad = additives[index];
        final color = _getRiskColor(ad.level);
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: color.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(ad.id, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(ad.name, style: const TextStyle(fontWeight: FontWeight.w600))),
                ],
              ),
              const SizedBox(height: 4),
              Text(ad.note, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            ],
          ),
        );
      },
    );
  }
}
