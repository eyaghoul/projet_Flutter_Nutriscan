import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:iconsax/iconsax.dart';

class ScannerImagePreview extends StatelessWidget {
  final Uint8List? imageBytes;

  const ScannerImagePreview({super.key, this.imageBytes});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 250,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: imageBytes != null && imageBytes!.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: Image.memory(imageBytes!, fit: BoxFit.cover),
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Iconsax.image, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 12),
                  Text("No image selected", style: TextStyle(color: Colors.grey[400])),
                ],
              ),
            ),
    ).animate().fadeIn().scale(curve: Curves.easeOutBack);
  }
}
