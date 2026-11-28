import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nutri_plan/services/food_data_service.dart';

void main() {
  test('barcode lookup keeps missing nutrition values unknown', () async {
    final client = MockClient((request) async {
      expect(request.url.host, 'world.openfoodfacts.org');
      expect(request.url.path, '/api/v3/product/12345678');
      return http.Response(
        jsonEncode({
          'status': 'success',
          'product': {
            'code': '12345678',
            'product_name': 'Test cereal',
            'nutriments': {'energy-kcal_100g': 250, 'proteins_100g': 8},
          },
        }),
        200,
      );
    });
    final service = FoodDataService(client: client);
    addTearDown(service.dispose);

    final results = await service.searchPackagedByBarcode('1234 5678');

    expect(results, hasLength(1));
    expect(results.single.name, 'Test cereal');
    expect(results.single.source, 'Open Food Facts');
    expect(results.single.calories, 250);
    expect(results.single.protein, 8);
    expect(results.single.carbohydrates, isNull);
    expect(results.single.fat, isNull);
  });

  test('name search fetches nutrition and filters unrelated products',
      () async {
    final client = MockClient((request) async {
      if (request.url.host == 'search.openfoodfacts.org') {
        expect(request.url.queryParameters['q'], 'apple');
        return http.Response(
          jsonEncode({
            'hits': [
              {'code': 'apple-code'},
              {'code': 'bread-code'},
            ],
          }),
          200,
        );
      }

      final code = request.url.pathSegments.last;
      final productName = code == 'apple-code' ? 'Apple slices' : 'Bread';
      return http.Response(
        jsonEncode({
          'status': 'success',
          'product': {
            'code': code,
            'product_name': productName,
            'nutriments': {'energy-kcal_100g': 52},
          },
        }),
        200,
      );
    });
    final service = FoodDataService(client: client);
    addTearDown(service.dispose);

    final results = await service.searchOpenFoodFactsByName(' apple ');

    expect(results, hasLength(1));
    expect(results.single.name, 'Apple slices');
    expect(results.single.calories, 52);
    expect(results.single.protein, isNull);
  });

  test('invalid barcode is rejected without making a request', () async {
    var requestMade = false;
    final client = MockClient((_) async {
      requestMade = true;
      return http.Response('{}', 200);
    });
    final service = FoodDataService(client: client);
    addTearDown(service.dispose);

    await expectLater(
      service.searchPackagedByBarcode('abc'),
      throwsA(isA<FoodDataServiceException>()),
    );
    expect(requestMade, isFalse);
  });
}
