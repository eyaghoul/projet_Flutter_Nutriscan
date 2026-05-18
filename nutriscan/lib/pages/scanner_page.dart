import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import '../provider/scanner_provider.dart';
import '../core/app_theme.dart';
import '../widgets/scanner_image_preview.dart';
import '../widgets/scanner_empty_state.dart';
import '../widgets/scanner_analysis_results.dart';

class ScannerPage extends ConsumerWidget {
  const ScannerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scanner = ref.watch(scannerProvider);

    return Scaffold(
      backgroundColor: AppTheme.beigeBg,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Column(
          children: [
            const Text("Scan Product", style: TextStyle(fontWeight: FontWeight.bold)),
            Text(
              "Scan the ingredients list to analyze health risks",
              style: TextStyle(fontSize: 12, color: Colors.grey[600], fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {},
            icon: const Icon(Iconsax.message_question, size: 18),
            label: const Text("Tips"),
            style: TextButton.styleFrom(foregroundColor: Colors.grey[700]),
          ),
          if (scanner.imageBytes != null)
            IconButton(
              icon: const Icon(Iconsax.trash, color: AppTheme.dangerRed),
              onPressed: () => ref.read(scannerProvider.notifier).reset(),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            ScannerImagePreview(imageBytes: scanner.imageBytes),
            const SizedBox(height: 24),
            if (scanner.imageBytes == null) const ScannerEmptyState(),
            if (scanner.imageBytes != null && scanner.result == null && !scanner.loading)
              _buildActionButtons(context, ref),
            if (scanner.loading) _buildLoadingState(),
            if (scanner.error != null) _buildErrorState(scanner.error!),
            if (scanner.result != null) ScannerAnalysisResults(result: scanner.result!),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () => ref.read(scannerProvider.notifier).scanImage(),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.scanning),
          SizedBox(width: 12),
          Text("Analyze with AI"),
        ],
      ),
    ).animate().fadeIn();
  }

  Widget _buildLoadingState() {
    return Column(
      children: [
        const SizedBox(height: 32),
        const CircularProgressIndicator(color: AppTheme.primaryGreen),
        const SizedBox(height: 16),
        Text("AI is reading ingredients...", style: TextStyle(color: Colors.grey[600])),
      ],
    ).animate().fadeIn();
  }

  Widget _buildErrorState(String message) {
    return Container(
      margin: const EdgeInsets.only(top: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.dangerRed.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Iconsax.danger, color: AppTheme.dangerRed),
          const SizedBox(width: 12),
          Expanded(child: Text(message, style: const TextStyle(color: AppTheme.dangerRed))),
        ],
      ),
    );
  }
}