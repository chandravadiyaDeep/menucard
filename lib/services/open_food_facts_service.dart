import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ProductLookupResult {
  const ProductLookupResult({
    required this.found,
    required this.message,
    this.name,
    this.brand,
    this.quantity,
    this.categories,
    this.ingredients,
  });

  final bool found;
  final String message;
  final String? name;
  final String? brand;
  final String? quantity;
  final String? categories;
  final String? ingredients;
}

class OpenFoodFactsService {
  Future<ProductLookupResult> lookup(String barcode) async {
    if (!RegExp(r'^\d{8,14}$').hasMatch(barcode)) {
      return const ProductLookupResult(
        found: false,
        message: 'This barcode is not a supported retail identifier.',
      );
    }

    final uri = Uri.https(
      'world.openfoodfacts.org',
      '/api/v3/product/$barcode.json',
      {
        'fields':
            'product_name,brands,quantity,categories,ingredients_text',
      },
    );
    final client = http.Client();

    try {
      final response = await client
          .get(
            uri,
            headers: const {
              'User-Agent': 'ScanWise/0.1 (mobile barcode lookup)',
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 9));

      if (response.statusCode != 200) {
        return const ProductLookupResult(
          found: false,
          message: 'The product catalogue is temporarily unavailable.',
        );
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final product = payload['product'];
      if (payload['status'] != 1 || product is! Map) {
        return const ProductLookupResult(
          found: false,
          message:
              'No matching food product was found in Open Food Facts. This does not mean the barcode is invalid.',
        );
      }

      String? readField(String key) {
        final value = product[key];
        if (value is String && value.trim().isNotEmpty) {
          return value.trim();
        }
        return null;
      }

      return ProductLookupResult(
        found: true,
        message: 'Product information found.',
        name: readField('product_name'),
        brand: readField('brands'),
        quantity: readField('quantity'),
        categories: readField('categories'),
        ingredients: readField('ingredients_text'),
      );
    } on TimeoutException {
      return const ProductLookupResult(
        found: false,
        message: 'The product lookup timed out. You can still use the scan result.',
      );
    } on FormatException {
      return const ProductLookupResult(
        found: false,
        message: 'The product catalogue returned an unreadable response.',
      );
    } catch (_) {
      return const ProductLookupResult(
        found: false,
        message: 'Product lookup is unavailable. Your scan is saved locally.',
      );
    } finally {
      client.close();
    }
  }
}
