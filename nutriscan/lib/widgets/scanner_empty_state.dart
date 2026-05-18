import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';
import '../provider/scanner_provider.dart';
import '../core/app_theme.dart';

class ScannerEmptyState extends ConsumerWidget {
  const ScannerEmptyState({super.key});

  Future<Uint8List?> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: source);
    if (file == null) return null;
    return await file.readAsBytes();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        // Main Card
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppTheme.pastelGreen, width: 2, strokeAlign: BorderSide.strokeAlignOutside),
            boxShadow: [
              BoxShadow(color: AppTheme.primaryGreen.withValues(alpha: 0.05), blurRadius: 20, offset: const Offset(0, 10)),
            ],
          ),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Illustration Placeholder
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: AppTheme.beigeBg,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Iconsax.scan_barcode, size: 50, color: AppTheme.primaryGreen),
                  ),
                  const SizedBox(width: 24),
                  // Text and Buttons
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Add a photo of the ingredients list",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.primaryGreen),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "We will detect allergens and dangerous additives to help you make safer choices.",
                          style: TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                        const SizedBox(height: 16),
                        if (!kIsWeb) ...[
                          ElevatedButton.icon(
                            onPressed: () async {
                              final img = await _pickImage(ImageSource.camera);
                              if (img != null) ref.read(scannerProvider.notifier).setImage(img);
                            },
                            icon: const Icon(Iconsax.camera),
                            label: const Text("Take a Photo"),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 48),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],
                        OutlinedButton.icon(
                          onPressed: () async {
                            final img = await _pickImage(ImageSource.gallery);
                            if (img != null) ref.read(scannerProvider.notifier).setImage(img);
                          },
                          icon: const Icon(Iconsax.document_upload),
                          label: const Text("Choose from Gallery"),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppTheme.primaryGreen,
                            side: const BorderSide(color: AppTheme.primaryGreen),
                            minimumSize: const Size(double.infinity, 48),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.lock, size: 14, color: Colors.grey),
                  SizedBox(width: 6),
                  Text("Your photos are private and secure.", style: TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              )
            ],
          ),
        ).animate().fadeIn(delay: 100.ms).slideY(begin: 0.1),

        const SizedBox(height: 24),

        // Info Row
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildInfoItem(Icons.energy_savings_leaf, "Detect Allergens", "Gluten, nuts, milk, eggs...", AppTheme.primaryGreen),
              _buildInfoItem(Icons.science, "Find Additives", "Identify dangerous E-numbers", AppTheme.warningAmber),
              _buildInfoItem(Icons.warning_amber_rounded, "Health Risk Score", "Get an overall risk level", AppTheme.dangerRed),
              _buildInfoItem(Icons.bar_chart, "Save & Track", "Keep a history of scans", AppTheme.primaryGreen),
            ],
          ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),

        const SizedBox(height: 24),

        // Tips Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primaryGreen.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Iconsax.lamp_on, color: AppTheme.primaryGreen, size: 24),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Tips for best results", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.primaryGreen)),
                    SizedBox(height: 4),
                    Text("Make sure the ingredients list is clear, well-lit and in focus.", style: TextStyle(fontSize: 13, color: Colors.black54)),
                  ],
                ),
              ),
            ],
          ),
        ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.1),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String title, String subtitle, Color color) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(height: 12),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}

