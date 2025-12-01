import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/food_item.dart';

class BarcodeService {
  static const String _baseUrl = 'https://world.openfoodfacts.org/api/v0/product';
  static const String _searchUrl = 'https://world.openfoodfacts.org/cgi/search.pl';

  /// Search for a product by barcode using Open Food Facts API
  /// Returns a FoodItem if found, null otherwise
  Future<FoodItem?> searchByBarcode(String barcode) async {
    try {
      final url = Uri.parse('$_baseUrl/$barcode.json');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        // Check if product was found
        if (data['status'] == 1 && data['product'] != null) {
          return _parseProduct(data['product'], barcode);
        }
      }
      
      return null;
    } catch (e) {
      print('Error fetching barcode data: $e');
      return null;
    }
  }

  /// Search for products by text query using Open Food Facts API
  /// Returns a list of FoodItems
  Future<List<FoodItem>> searchByText(String query) async {
    try {
      final url = Uri.parse(_searchUrl).replace(queryParameters: {
        'search_terms': query,
        'search_simple': '1',
        'action': 'process',
        'json': '1',
        'page_size': '10',
      });

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['products'] != null && data['products'] is List) {
          final products = data['products'] as List;
          return products
              .map((product) => _parseProduct(product, product['_id'] ?? ''))
              .where((item) => item != null)
              .cast<FoodItem>()
              .toList();
        }
      }
      
      return [];
    } catch (e) {
      print('Error searching Open Food Facts: $e');
      return [];
    }
  }

  /// Parse Open Food Facts product data into FoodItem
  FoodItem? _parseProduct(Map<String, dynamic> product, String id) {
    try {
      // Get product name
      final name = product['product_name'] ?? 
                   product['product_name_en'] ?? 
                   'Unknown Product';

      // Skip products without names
      if (name == 'Unknown Product') return null;

      // Get nutrient data (per 100g)
      final nutriments = product['nutriments'] ?? {};
      
      // Extract macros (Open Food Facts uses grams per 100g)
      final calories = (nutriments['energy-kcal_100g'] ?? 
                       nutriments['energy-kcal'] ?? 
                       0.0).toDouble();
      
      final protein = (nutriments['proteins_100g'] ?? 
                      nutriments['proteins'] ?? 
                      0.0).toDouble();
      
      final carbs = (nutriments['carbohydrates_100g'] ?? 
                    nutriments['carbohydrates'] ?? 
                    0.0).toDouble();
      
      final fat = (nutriments['fat_100g'] ?? 
                  nutriments['fat'] ?? 
                  0.0).toDouble();

      // Get serving size (default to 100g if not specified)
      final servingSize = (nutriments['serving_quantity'] ?? 100.0).toDouble();
      final servingUnit = product['serving_quantity_unit'] ?? 'g';

      return FoodItem(
        id: id,
        name: name,
        calories: calories,
        protein: protein,
        carbs: carbs,
        fat: fat,
        servingSize: servingSize,
        servingUnit: servingUnit,
        quantity: 1.0,
        mealType: null,
      );
    } catch (e) {
      print('Error parsing product: $e');
      return null;
    }
  }
}
