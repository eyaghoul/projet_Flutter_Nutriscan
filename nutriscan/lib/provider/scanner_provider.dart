import 'dart:typed_data';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api_client.dart';
import '../models/scan_result.dart';
import 'scan_provider.dart';
import 'user_provider.dart';

class ScanState {
  final bool loading;
  final Uint8List? imageBytes;
  final ScanResult? result;
  final String? error;

  ScanState({
    this.loading = false,
    this.imageBytes,
    this.result,
    this.error,
  });

  ScanState copyWith({
    bool? loading,
    Uint8List? imageBytes,
    ScanResult? result,
    String? error,
  }) {
    return ScanState(
      loading: loading ?? this.loading,
      imageBytes: imageBytes ?? this.imageBytes,
      result: result ?? this.result,
      error: error,
    );
  }
}

class ScannerNotifier extends StateNotifier<ScanState> {
  ScannerNotifier(this.ref) : super(ScanState());

  final Ref ref;
  final ApiClient api = ApiClient();

// Set the image bytes to be scanned
  void setImage(Uint8List bytes) {
    state = state.copyWith(imageBytes: bytes, result: null, error: null);
  }

  Future<void> scanImage() async {
    if (state.imageBytes == null) return;

    state = state.copyWith(loading: true, error: null);

    try {
      final user = ref.read(userProvider);
      if (user.userId == null) {
        state = state.copyWith(loading: false, error: "User not logged in");
        return;
      }

      final response = await api.scanImage(state.imageBytes!, userId: user.userId);
      
      final analysisData = response["analysis"] ?? {};
      final scanResult = ScanResult.fromJson(analysisData);

      state = state.copyWith(
        loading: false,
        result: scanResult,
      );

      // Add scan to the centralized scan provider
      final scanData = ScanData(
        id: response["id"] ?? 0,
        productName: "Scanned Product",
        ingredients: response["text"] ?? "",
        items: analysisData,
        healthStatus: analysisData["risk_level"] == "low" ? "safe" : "concerning",
        createdAt: DateTime.now().toIso8601String(),
      );

      ref.read(scanProvider(user.userId!).notifier).addScan(scanData);
    } catch (e) {
      state = state.copyWith(
        loading: false, 
        error: "Failed to analyze image. Please try again."
      );
    }
  }

  void reset() {
    state = ScanState();
  }
}

final scannerProvider = StateNotifierProvider<ScannerNotifier, ScanState>((ref) {
  return ScannerNotifier(ref);
});
