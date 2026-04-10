import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Nutrition data returned from Open Food Facts API.
class NutritionInfo {
  const NutritionInfo({
    required this.productName,
    this.energyKcal,
    this.fat,
    this.carbohydrates,
    this.proteins,
    this.fiber,
    this.salt,
  });

  final String productName;
  final double? energyKcal;
  final double? fat;
  final double? carbohydrates;
  final double? proteins;
  final double? fiber;
  final double? salt;
}

/// Service for looking up food products via Open Food Facts.
class OpenFoodFactsService {
  OpenFoodFactsService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const _baseUrl = 'https://world.openfoodfacts.org/api/v2/product';

  /// Search for a product by its barcode.
  ///
  /// Returns [NutritionInfo] if found, or `null` on any error.
  Future<NutritionInfo?> searchByBarcode(String barcode) async {
    if (barcode.isEmpty) return null;

    try {
      final uri = Uri.parse('$_baseUrl/$barcode.json');
      final response = await _client.get(uri).timeout(
            const Duration(seconds: 10),
          );

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final status = data['status'] as int?;
      if (status != 1) return null;

      final product = data['product'] as Map<String, dynamic>?;
      if (product == null) return null;

      final name = product['product_name'] as String?;
      if (name == null || name.isEmpty) return null;

      final nutrients = product['nutriments'] as Map<String, dynamic>? ?? {};

      return NutritionInfo(
        productName: name,
        energyKcal: _toDouble(nutrients['energy-kcal_100g']),
        fat: _toDouble(nutrients['fat_100g']),
        carbohydrates: _toDouble(nutrients['carbohydrates_100g']),
        proteins: _toDouble(nutrients['proteins_100g']),
        fiber: _toDouble(nutrients['fiber_100g']),
        salt: _toDouble(nutrients['salt_100g']),
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('OpenFoodFactsService error: $e');
      }
      return null;
    }
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }
}
