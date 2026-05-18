import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/app_theme.dart';
import '../provider/user_provider.dart';
import '../provider/scan_provider.dart';

class HistoryPage extends ConsumerStatefulWidget {
  const HistoryPage({super.key});

  @override
  ConsumerState<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends ConsumerState<HistoryPage> {
  @override
  void initState() {
    super.initState();
    final user = ref.read(userProvider);
    if (user.userId != null) {
      ref.read(scanProvider(user.userId!).notifier).loadScans();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);

    if (user.userId == null) {
      return Scaffold(
        backgroundColor: AppTheme.beigeBg,
        body: const Center(child: Text("Not logged in")),
      );
    }

    final scanState = ref.watch(scanProvider(user.userId!));

    return Scaffold(
      backgroundColor: AppTheme.beigeBg,
      body: scanState.scans.isEmpty
          ? const Center(child: Text("No scans yet"))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: scanState.scans.length,
              itemBuilder: (context, index) {
                final scan = scanState.scans[index];
                final isSafe = scan.healthStatus == 'safe';
                final statusColor = isSafe ? AppTheme.primaryGreen : AppTheme.dangerRed;
                final statusText = isSafe ? 'Safe' : 'Concerning';

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(scan.productName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                Text(_formatDate(scan.createdAt), style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(6)),
                            child: Text(statusText, style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.bold)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(scan.ingredients, style: TextStyle(fontSize: 12, color: Colors.grey[600]), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 8),
                      _buildItemsList(scan.items),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildItemsList(Map<String, dynamic> items) {
    if (items.isEmpty) return const SizedBox.shrink();

    final allergens = items['allergens'] ?? [];
    final additives = items['additives'] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (allergens.isNotEmpty) ...[
          Text('Allergens: ${allergens.length}', style: TextStyle(fontSize: 11, color: AppTheme.dangerRed, fontWeight: FontWeight.bold)),
        ],
        if (additives.isNotEmpty) ...[
          Text('Additives: ${additives.length}', style: TextStyle(fontSize: 11, color: AppTheme.warningAmber, fontWeight: FontWeight.bold)),
        ],
      ],
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateStr;
    }
  }
}
