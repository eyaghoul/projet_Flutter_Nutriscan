import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api_client.dart';

class ScanData {
  final int id;
  final String productName;
  final String ingredients;
  final Map<String, dynamic> items;
  final String healthStatus;
  final String createdAt;

  ScanData({
    required this.id,
    required this.productName,
    required this.ingredients,
    required this.items,
    required this.healthStatus,
    required this.createdAt,
  });

  factory ScanData.fromJson(Map<String, dynamic> json) {
    return ScanData(
      id: json['id'] ?? 0,
      productName: json['product_name'] ?? 'Unknown',
      ingredients: json['ingredients'] ?? '',
      items: json['items'] ?? {},
      healthStatus: json['health_status'] ?? 'unknown',
      createdAt: json['created_at'] ?? '',
    );
  }
}

class ScanState {
  final List<ScanData> scans;
  final int totalScans;
  final int healthyScans;
  final double healthScore;
  final int scanStreak;

  ScanState({
    required this.scans,
    required this.totalScans,
    required this.healthyScans,
    required this.healthScore,
    required this.scanStreak,
  });

  ScanState copyWith({
    List<ScanData>? scans,
    int? totalScans,
    int? healthyScans,
    double? healthScore,
    int? scanStreak,
  }) {
    return ScanState(
      scans: scans ?? this.scans,
      totalScans: totalScans ?? this.totalScans,
      healthyScans: healthyScans ?? this.healthyScans,
      healthScore: healthScore ?? this.healthScore,
      scanStreak: scanStreak ?? this.scanStreak,
    );
  }
}

class ScanNotifier extends StateNotifier<ScanState> {
  final ApiClient _api;
  final int userId;

  ScanNotifier(this._api, this.userId)
      : super(ScanState(
          scans: [],
          totalScans: 0,
          healthyScans: 0,
          healthScore: 0,
          scanStreak: 0,
        ));

  Future<void> loadScans() async {
    try {
      final response = await _api.getScans(userId, page: 1, pageSize: 3);
      final scansData = (response['scans'] as List?)?.map((s) => ScanData.fromJson(s)).toList() ?? [];
      final stats = await _api.getStatistics(userId);

      state = state.copyWith(
        scans: scansData,
        totalScans: stats['total_scans'] ?? 0,
        healthyScans: stats['healthy_scans'] ?? 0,
        healthScore: (stats['health_score'] ?? 0).toDouble(),
        scanStreak: stats['scan_streak'] ?? 0,
      );
    } catch (e) {
      // Error loading scans
    }
  }

  void addScan(ScanData scan) {
    final newScans = [scan, ...state.scans];
    final newHealthy = state.healthyScans + (scan.healthStatus == 'safe' ? 1 : 0);
    final newTotal = state.totalScans + 1;
    final newScore = (newHealthy / newTotal * 100);

    state = state.copyWith(
      scans: newScans,
      totalScans: newTotal,
      healthyScans: newHealthy,
      healthScore: newScore,
      scanStreak: state.scanStreak + 1,
    );
  }

  void reset() {
    state = ScanState(
      scans: [],
      totalScans: 0,
      healthyScans: 0,
      healthScore: 0,
      scanStreak: 0,
    );
  }
}

final scanProvider = StateNotifierProvider.family<ScanNotifier, ScanState, int>((ref, userId) {
  return ScanNotifier(ApiClient(), userId);
});
