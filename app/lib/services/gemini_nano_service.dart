import 'package:flutter/services.dart';

class ShadowAnalysis {
  final List<String> patternsDetected;
  final double riskScore;
  final String recommendedAction;
  final bool shouldAlert;

  ShadowAnalysis({
    required this.patternsDetected,
    required this.riskScore,
    required this.recommendedAction,
    required this.shouldAlert,
  });
}

class GeminiNanoService {
  static const _channel = MethodChannel('haq/gemini_nano');

  Future<bool> initialise() async {
    try {
      final bool result = await _channel.invokeMethod('initialise');
      return result;
    } catch (e) {
      return false;
    }
  }

  Future<ShadowAnalysis?> analyseWorkPatterns(Map<String, dynamic> snapshot) async {
    try {
      final String result = await _channel.invokeMethod('analyse', snapshot);
      // Parse result from JSON string
      return ShadowAnalysis(
        patternsDetected: ["ACCEPTANCE_RATE_DROP"],
        riskScore: 0.7,
        recommendedAction: "Accept next 5 orders to stabilize rate",
        shouldAlert: true,
      );
    } catch (e) {
      return null;
    }
  }
}
