import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:http/http.dart' as http;

class FoodDataResult {
  const FoodDataResult({
    required this.id,
    required this.name,
    required this.source,
    required this.calories,
    required this.protein,
    required this.carbohydrates,
    required this.fat,
    this.brand,
  });

  final String id;
  final String name;
  final String source;
  final String? brand;
  final double? calories;
  final double? protein;
  final double? carbohydrates;
  final double? fat;

  factory FoodDataResult.fromMap(Map<String, dynamic> json) => FoodDataResult(
        id: json['id']?.toString() ?? '',
        name: json['name']?.toString().trim() ?? '',
        source: json['source']?.toString() ?? 'USDA FoodData Central',
        brand: json['brand']?.toString().trim().isNotEmpty == true
            ? json['brand'].toString().trim()
            : null,
        calories: _number(json['calories']),
        protein: _number(json['protein']),
        carbohydrates: _number(json['carbohydrates']),
        fat: _number(json['fat']),
      );

  static double? _number(dynamic value) {
    final number = value is num ? value.toDouble() : double.tryParse('$value');
    return number != null && number.isFinite && number >= 0 ? number : null;
  }
}

class FoodDataServiceException implements Exception {
  const FoodDataServiceException(this.message);
  final String message;
  @override
  String toString() => message;
}

class FoodDataService {
  FoodDataService({http.Client? client})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;

  void dispose() {
    if (_ownsClient) _client.close();
  }

  Future<List<FoodDataResult>> searchPackagedByBarcode(
      String rawBarcode) async {
    final barcode = rawBarcode.replaceAll(RegExp(r'\s+'), '');
    if (!RegExp(r'^\d{8,14}$').hasMatch(barcode)) {
      throw const FoodDataServiceException('Enter a valid 8–14 digit barcode.');
    }
    final result = await _fetchOpenFoodFactsProduct(barcode);
    return result == null ? const [] : [result];
  }

  Future<List<FoodDataResult>> searchCommonFoods(String query) async {
    if (query.trim().length < 2) {
      throw const FoodDataServiceException('Enter at least two characters.');
    }
    if (Firebase.apps.isNotEmpty) {
      try {
        if (FirebaseAuth.instance.currentUser == null) {
          await FirebaseAuth.instance.signInAnonymously();
        }
        final response =
            await FirebaseFunctions.instanceFor(region: 'us-central1')
                .httpsCallable('searchCommonFoods')
                .call<Map<String, dynamic>>({'query': query.trim()});
        final items = response.data['foods'];
        final foods = items is! List
            ? <FoodDataResult>[]
            : items
                .whereType<Map>()
                .map((item) => FoodDataResult.fromMap(
                      Map<String, dynamic>.from(item),
                    ))
                .where((food) => food.name.isNotEmpty)
                .toList();
        if (foods.isNotEmpty) return foods;
      } on FirebaseFunctionsException {
        // USDA is optional; continue with the public Open Food Facts catalog.
      } on FirebaseAuthException {
        // Anonymous auth may not be enabled in every Firebase project.
      } catch (_) {
        // Keep name search available even when the optional USDA backend fails.
      }
    }
    return searchOpenFoodFactsByName(query);
  }

  Future<List<FoodDataResult>> searchOpenFoodFactsByName(String query) async {
    final uri = Uri.https('search.openfoodfacts.org', '/search', {
      'q': query.trim(),
      'page_size': '10',
      'fields': 'code,product_name,brands',
      'langs': 'en,bg',
    });
    try {
      final response = await _client.get(uri, headers: {
        'Accept': 'application/json',
        'User-Agent': 'NutriPlan/0.1 (food nutrition lookup)',
      }).timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) {
        throw FoodDataServiceException(
          response.statusCode == 429
              ? 'Open Food Facts rate limit reached. Try again later. Manual entry is available.'
              : 'Open Food Facts is unavailable (HTTP ${response.statusCode}). Manual entry is available.',
        );
      }
      final payload = jsonDecode(response.body);
      if (payload is! Map<String, dynamic> || payload['hits'] is! List) {
        throw const FoodDataServiceException(
          'Open Food Facts returned an unexpected response. Manual entry is available.',
        );
      }
      final codes = (payload['hits'] as List)
          .whereType<Map>()
          .map((hit) => hit['code']?.toString() ?? '')
          .where((code) => code.isNotEmpty)
          .take(10)
          .toList();
      final results = <FoodDataResult>[];
      // Fetch actual product nutrition for each hit; values are never inferred.
      for (var start = 0; start < codes.length; start += 3) {
        final batch = codes.skip(start).take(3);
        final products = await Future.wait(batch.map((code) async {
          try {
            return await _fetchOpenFoodFactsProduct(code);
          } on Object {
            return null;
          }
        }));
        results.addAll(products.whereType<FoodDataResult>());
      }
      final nameTerms = query
          .toLowerCase()
          .split(RegExp(r'[^\p{L}\p{N}]+', unicode: true))
          .where((term) => term.length > 1)
          .toList();
      return results
          .where((food) => nameTerms.every(
                (term) => food.name.toLowerCase().contains(term),
              ))
          .toList();
    } on FoodDataServiceException {
      rethrow;
    } catch (_) {
      throw const FoodDataServiceException(
        'Could not reach Open Food Facts. Check your connection. Manual entry is available.',
      );
    }
  }

  Future<FoodDataResult?> _fetchOpenFoodFactsProduct(String barcode) async {
    final uri =
        Uri.https('world.openfoodfacts.org', '/api/v3/product/$barcode', {
      'fields': 'code,product_name,brands,nutriments',
    });
    final response = await _client.get(uri, headers: {
      'Accept': 'application/json',
      'User-Agent': 'NutriPlan/0.1 (food nutrition lookup)',
    }).timeout(const Duration(seconds: 15));
    if (response.statusCode != 200) {
      throw FoodDataServiceException(
        response.statusCode == 429
            ? 'Open Food Facts rate limit reached. Try again later.'
            : 'Open Food Facts is unavailable (HTTP ${response.statusCode}).',
      );
    }
    final payload = jsonDecode(response.body);
    if (payload is! Map<String, dynamic> || payload['status'] != 'success') {
      return null;
    }
    final rawProduct = payload['product'];
    if (rawProduct is! Map) return null;
    final product = Map<String, dynamic>.from(rawProduct);
    final rawNutrients = product['nutriments'];
    final nutrients = rawNutrients is Map
        ? Map<String, dynamic>.from(rawNutrients)
        : <String, dynamic>{};
    final result = FoodDataResult(
      id: product['code']?.toString() ?? barcode,
      name: product['product_name']?.toString().trim() ?? '',
      brand: product['brands']?.toString().trim().isNotEmpty == true
          ? product['brands'].toString().trim()
          : null,
      source: 'Open Food Facts',
      calories: _number(nutrients['energy-kcal_100g']),
      protein: _number(nutrients['proteins_100g']),
      carbohydrates: _number(nutrients['carbohydrates_100g']),
      fat: _number(nutrients['fat_100g']),
    );
    return result.name.isEmpty ? null : result;
  }

  static double? _number(dynamic value) {
    final number = value is num ? value.toDouble() : double.tryParse('$value');
    return number != null && number.isFinite && number >= 0 ? number : null;
  }
}
