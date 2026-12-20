import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../game/remote.dart';
import '../l10n/app_lang.dart';
import '../models/nutrition_models.dart';

/// Signature of GameState.serverCall.
typedef ServerCall = Future<Map<String, dynamic>?> Function(String action, Map<String, dynamic> data,
    {Duration? timeout});

class NutritionService {
  NutritionService._();

  /// Sends the photo through the logged-in server call and returns the nutrition breakdown.
  static Future<NutritionAnalysisResult> analyzeFoodImage({
    required Uint8List imageBytes,
    required ServerCall call,
    String mimeType = 'image/jpeg',
  }) async {
    final Map<String, dynamic>? data;
    try {
      data = await call(
        'analyzeNutrition',
        {'image': base64Encode(imageBytes), 'mimeType': mimeType},
        timeout: const Duration(seconds: 40),
      );
    } on RemoteError catch (e) {
      throw Exception(e.message);
    }
    if (data == null) throw Exception(AppLang.now('err.offline'));
    try {
      return NutritionAnalysisResult.fromJson(data);
    } on Object catch (e) {
      throw Exception('${AppLang.now('err.parse')}: $e');
    }
  }

  /// Demo / Sinov uchun taomlar generatori
  static NutritionAnalysisResult getSampleDish() {
    return NutritionAnalysisResult(
      dishName: "O'zbekcha Palov",
      confidenceScore: 0.95,
      totalCalories: 680,
      totalMacros: Macronutrients(proteinG: 32.0, carbsG: 82.0, fatG: 24.0),
      ingredients: [
        FoodIngredient(
          name: "Lazer guruch",
          estimatedWeightG: 200,
          calories: 270,
          proteinG: 5.4,
          carbsG: 60.0,
          fatG: 1.0,
        ),
        FoodIngredient(
          name: "Mol go'shti (lahm)",
          estimatedWeightG: 140,
          calories: 250,
          proteinG: 26.0,
          carbsG: 0.0,
          fatG: 16.0,
        ),
        FoodIngredient(
          name: "Sariq sabzi",
          estimatedWeightG: 80,
          calories: 35,
          proteinG: 0.8,
          carbsG: 8.0,
          fatG: 0.2,
        ),
        FoodIngredient(
          name: "Zig'ir va paxta yog'i",
          estimatedWeightG: 14,
          calories: 125,
          proteinG: 0.0,
          carbsG: 0.0,
          fatG: 14.0,
        ),
      ],
    );
  }
}
