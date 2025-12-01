import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/food_item.dart';
import 'barcode_service.dart';

class NutritionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final BarcodeService _barcodeService = BarcodeService();

  // Local database of common foods
  // Values are generally per 100g or 1 unit
  static final List<FoodItem> _foodDatabase = [
    // Proteins
    FoodItem(id: 'chicken_breast', name: 'Chicken Breast (Cooked)', calories: 165, protein: 31, carbs: 0, fat: 3.6, fiber: 0, sugar: 0, sodium: 74, servingSize: 100, servingUnit: 'g'),
    FoodItem(id: 'egg_large', name: 'Egg (Large)', calories: 72, protein: 6.3, carbs: 0.4, fat: 4.8, fiber: 0, sugar: 0.2, sodium: 71, servingSize: 1, servingUnit: 'large egg'),
    FoodItem(id: 'salmon', name: 'Salmon (Cooked)', calories: 208, protein: 20, carbs: 0, fat: 13, fiber: 0, sugar: 0, sodium: 59, servingSize: 100, servingUnit: 'g'),
    FoodItem(id: 'tuna_canned', name: 'Tuna (Canned in Water)', calories: 116, protein: 26, carbs: 0, fat: 1, fiber: 0, sugar: 0, sodium: 300, servingSize: 100, servingUnit: 'g'),
    FoodItem(id: 'whey_protein', name: 'Whey Protein Scoop', calories: 120, protein: 24, carbs: 3, fat: 1.5, fiber: 0, sugar: 1, sodium: 50, servingSize: 1, servingUnit: 'scoop'),
    FoodItem(id: 'greek_yogurt', name: 'Greek Yogurt (Non-fat)', calories: 59, protein: 10, carbs: 3.6, fat: 0.4, fiber: 0, sugar: 3.2, sodium: 36, servingSize: 100, servingUnit: 'g'),
    FoodItem(id: 'tofu', name: 'Tofu (Firm)', calories: 144, protein: 15, carbs: 3, fat: 8, fiber: 2.3, sugar: 0.5, sodium: 14, servingSize: 100, servingUnit: 'g'),
    
    // Carbs
    FoodItem(id: 'rice_white', name: 'White Rice (Cooked)', calories: 130, protein: 2.7, carbs: 28, fat: 0.3, fiber: 0.4, sugar: 0.1, sodium: 1, servingSize: 100, servingUnit: 'g'),
    FoodItem(id: 'rice_brown', name: 'Brown Rice (Cooked)', calories: 111, protein: 2.6, carbs: 23, fat: 0.9, fiber: 1.8, sugar: 0.4, sodium: 5, servingSize: 100, servingUnit: 'g'),
    FoodItem(id: 'oats', name: 'Oats (Rolled, Raw)', calories: 389, protein: 16.9, carbs: 66, fat: 6.9, fiber: 10.6, sugar: 0, sodium: 2, servingSize: 100, servingUnit: 'g'),
    FoodItem(id: 'potato', name: 'Potato (Boiled)', calories: 87, protein: 1.9, carbs: 20, fat: 0.1, fiber: 1.8, sugar: 0.9, sodium: 4, servingSize: 100, servingUnit: 'g'),
    FoodItem(id: 'sweet_potato', name: 'Sweet Potato (Baked)', calories: 90, protein: 2, carbs: 20.7, fat: 0.2, fiber: 3.3, sugar: 6.5, sodium: 36, servingSize: 100, servingUnit: 'g'),
    FoodItem(id: 'bread_slice', name: 'Bread (Whole Wheat)', calories: 80, protein: 4, carbs: 13, fat: 1, fiber: 2, sugar: 1.5, sodium: 130, servingSize: 1, servingUnit: 'slice'),
    FoodItem(id: 'banana', name: 'Banana (Medium)', calories: 105, protein: 1.3, carbs: 27, fat: 0.3, fiber: 3.1, sugar: 14, sodium: 1, servingSize: 1, servingUnit: 'medium'),
    FoodItem(id: 'apple', name: 'Apple (Medium)', calories: 95, protein: 0.5, carbs: 25, fat: 0.3, fiber: 4.4, sugar: 19, sodium: 2, servingSize: 1, servingUnit: 'medium'),
    
    // Fats
    FoodItem(id: 'almonds', name: 'Almonds', calories: 579, protein: 21, carbs: 22, fat: 50, fiber: 12.5, sugar: 4.4, sodium: 1, servingSize: 100, servingUnit: 'g'),
    FoodItem(id: 'peanut_butter', name: 'Peanut Butter', calories: 188, protein: 8, carbs: 6, fat: 16, fiber: 1.9, sugar: 3, sodium: 140, servingSize: 2, servingUnit: 'tbsp'),
    FoodItem(id: 'avocado', name: 'Avocado', calories: 160, protein: 2, carbs: 8.5, fat: 14.7, fiber: 6.7, sugar: 0.7, sodium: 7, servingSize: 100, servingUnit: 'g'),
    FoodItem(id: 'olive_oil', name: 'Olive Oil', calories: 119, protein: 0, carbs: 0, fat: 13.5, fiber: 0, sugar: 0, sodium: 0, servingSize: 1, servingUnit: 'tbsp'),
    
    // Others
    FoodItem(id: 'milk_whole', name: 'Milk (Whole)', calories: 61, protein: 3.2, carbs: 4.8, fat: 3.3, servingSize: 100, servingUnit: 'ml'),
    FoodItem(id: 'milk_skim', name: 'Milk (Skim)', calories: 35, protein: 3.4, carbs: 5, fat: 0.1, servingSize: 100, servingUnit: 'ml'),
    // Indian Cuisine - Breads & Rice
    FoodItem(id: 'roti_wheat', name: 'Roti (Whole Wheat)', calories: 104, protein: 3.4, carbs: 22, fat: 0.6, servingSize: 1, servingUnit: 'medium roti'),
    FoodItem(id: 'chapati', name: 'Chapati', calories: 71, protein: 3, carbs: 15, fat: 0.4, servingSize: 1, servingUnit: 'medium chapati'),
    FoodItem(id: 'naan_plain', name: 'Naan (Plain)', calories: 262, protein: 9, carbs: 45, fat: 5, servingSize: 1, servingUnit: 'piece'),
    FoodItem(id: 'naan_butter', name: 'Butter Naan', calories: 317, protein: 9, carbs: 46, fat: 10, servingSize: 1, servingUnit: 'piece'),
    FoodItem(id: 'paratha_plain', name: 'Paratha (Plain)', calories: 180, protein: 4, carbs: 28, fat: 6, servingSize: 1, servingUnit: 'medium paratha'),
    FoodItem(id: 'aloo_paratha', name: 'Aloo Paratha', calories: 290, protein: 6, carbs: 45, fat: 10, servingSize: 1, servingUnit: 'medium paratha'),
    FoodItem(id: 'paneer_paratha', name: 'Paneer Paratha', calories: 330, protein: 12, carbs: 38, fat: 14, servingSize: 1, servingUnit: 'medium paratha'),
    FoodItem(id: 'dosa_plain', name: 'Dosa (Plain)', calories: 133, protein: 3, carbs: 23, fat: 3, servingSize: 1, servingUnit: 'medium dosa'),
    FoodItem(id: 'masala_dosa', name: 'Masala Dosa', calories: 387, protein: 6, carbs: 55, fat: 16, servingSize: 1, servingUnit: 'medium dosa'),
    FoodItem(id: 'idli', name: 'Idli', calories: 39, protein: 2, carbs: 8, fat: 0.2, servingSize: 1, servingUnit: 'medium idli'),
    FoodItem(id: 'vada_medu', name: 'Medu Vada', calories: 97, protein: 2.5, carbs: 10, fat: 5.5, servingSize: 1, servingUnit: 'medium vada'),
    FoodItem(id: 'poha', name: 'Poha (Cooked)', calories: 180, protein: 3, carbs: 35, fat: 4, servingSize: 1, servingUnit: 'bowl (150g)'),
    FoodItem(id: 'upma', name: 'Upma', calories: 192, protein: 4, carbs: 30, fat: 6, servingSize: 1, servingUnit: 'bowl (150g)'),
    FoodItem(id: 'biryani_chicken', name: 'Chicken Biryani', calories: 292, protein: 14, carbs: 35, fat: 10, servingSize: 200, servingUnit: 'g'),
    FoodItem(id: 'biryani_veg', name: 'Veg Biryani', calories: 240, protein: 5, carbs: 40, fat: 7, servingSize: 200, servingUnit: 'g'),
    FoodItem(id: 'khichdi', name: 'Khichdi', calories: 177, protein: 6, carbs: 32, fat: 3, servingSize: 200, servingUnit: 'g'),
    FoodItem(id: 'curd_rice', name: 'Curd Rice', calories: 210, protein: 7, carbs: 35, fat: 5, servingSize: 200, servingUnit: 'g'),

    // Indian Cuisine - Curries & Dals
    FoodItem(id: 'dal_tadka', name: 'Dal Tadka', calories: 166, protein: 8, carbs: 20, fat: 6, servingSize: 150, servingUnit: 'g'),
    FoodItem(id: 'dal_makhani', name: 'Dal Makhani', calories: 278, protein: 10, carbs: 25, fat: 16, servingSize: 150, servingUnit: 'g'),
    FoodItem(id: 'chana_masala', name: 'Chana Masala', calories: 185, protein: 7, carbs: 28, fat: 5, servingSize: 150, servingUnit: 'g'),
    FoodItem(id: 'rajma', name: 'Rajma Curry', calories: 190, protein: 8, carbs: 30, fat: 5, servingSize: 150, servingUnit: 'g'),
    FoodItem(id: 'paneer_butter_masala', name: 'Paneer Butter Masala', calories: 350, protein: 12, carbs: 15, fat: 28, servingSize: 150, servingUnit: 'g'),
    FoodItem(id: 'palak_paneer', name: 'Palak Paneer', calories: 240, protein: 14, carbs: 8, fat: 18, servingSize: 150, servingUnit: 'g'),
    FoodItem(id: 'chicken_curry', name: 'Chicken Curry', calories: 243, protein: 22, carbs: 8, fat: 14, servingSize: 150, servingUnit: 'g'),
    FoodItem(id: 'butter_chicken', name: 'Butter Chicken', calories: 380, protein: 20, carbs: 12, fat: 28, servingSize: 150, servingUnit: 'g'),
    FoodItem(id: 'sambar', name: 'Sambar', calories: 130, protein: 5, carbs: 22, fat: 2, servingSize: 200, servingUnit: 'ml'),
    FoodItem(id: 'rasam', name: 'Rasam', calories: 80, protein: 2, carbs: 15, fat: 1, servingSize: 200, servingUnit: 'ml'),

    // Indian Cuisine - Snacks & Sides
    FoodItem(id: 'samosa', name: 'Samosa', calories: 262, protein: 3, carbs: 24, fat: 17, servingSize: 1, servingUnit: 'piece'),
    FoodItem(id: 'pakora', name: 'Pakora (Onion)', calories: 80, protein: 2, carbs: 8, fat: 5, servingSize: 1, servingUnit: 'piece'),
    FoodItem(id: 'dhokla', name: 'Dhokla', calories: 152, protein: 6, carbs: 25, fat: 4, servingSize: 100, servingUnit: 'g'),
    FoodItem(id: 'papdi_chaat', name: 'Papdi Chaat', calories: 270, protein: 5, carbs: 35, fat: 12, servingSize: 1, servingUnit: 'plate'),
    FoodItem(id: 'pani_puri', name: 'Pani Puri', calories: 36, protein: 1, carbs: 8, fat: 0.5, servingSize: 1, servingUnit: 'puri'),
  ];

  /// Search for food items with multi-tier approach:
  /// 1. Search local USDA database
  /// 2. Search Firestore custom_foods
  /// 3. Fallback to Open Food Facts API and cache results
  Future<List<FoodItem>> searchFood(String query) async {
    if (query.isEmpty) return [];
    
    final lowerQuery = query.toLowerCase();
    final List<FoodItem> allResults = [];

    // 1. Search local USDA database with smart matching
    final localResults = _foodDatabase.where((item) {
      final itemName = item.name.toLowerCase();
      // Prioritize word boundary matches over substring matches
      return itemName.contains(lowerQuery);
    }).toList();
    
    // Filter for better matches - prioritize items that start with query or have word boundaries
    final goodLocalMatches = localResults.where((item) {
      final itemName = item.name.toLowerCase();
      final words = itemName.split(' ');
      // Check if query matches start of name or any complete word
      return itemName.startsWith(lowerQuery) || 
             words.any((word) => word.startsWith(lowerQuery));
    }).toList();
    
    // If we have good local matches, use those
    if (goodLocalMatches.isNotEmpty) {
      allResults.addAll(goodLocalMatches);
    } else if (localResults.isNotEmpty && localResults.length <= 3) {
      // If we only have a few weak matches, include them but also search API
      allResults.addAll(localResults);
    }

    // 2. Search Firestore custom_foods
    try {
      final customResults = await _searchCustomFoods(lowerQuery);
      allResults.addAll(customResults);
    } catch (e) {
      print('Error searching custom foods: $e');
    }

    // 3. If no good results or only weak matches, fallback to Open Food Facts
    if (allResults.isEmpty || (goodLocalMatches.isEmpty && localResults.length <= 3)) {
      try {
        final openFoodResults = await _barcodeService.searchByText(query);
        if (openFoodResults.isNotEmpty) {
          // Cache the first few results to Firestore
          for (var food in openFoodResults.take(5)) {
            await _saveCustomFood(food);
          }
          // If we had weak local matches, prioritize API results
          if (allResults.isNotEmpty && goodLocalMatches.isEmpty) {
            return [...openFoodResults, ...allResults];
          }
          allResults.addAll(openFoodResults);
        }
      } catch (e) {
        print('Error searching Open Food Facts: $e');
      }
    }

    return allResults;
  }

  /// Search Firestore custom_foods collection
  Future<List<FoodItem>> _searchCustomFoods(String query) async {
    try {
      final snapshot = await _firestore
          .collection('custom_foods')
          .where('nameLower', isGreaterThanOrEqualTo: query)
          .where('nameLower', isLessThan: query + 'z')
          .limit(10)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return FoodItem(
          id: doc.id,
          name: data['name'] ?? '',
          calories: (data['calories'] ?? 0).toDouble(),
          protein: (data['protein'] ?? 0).toDouble(),
          carbs: (data['carbs'] ?? 0).toDouble(),
          fat: (data['fat'] ?? 0).toDouble(),
          servingSize: (data['servingSize'] ?? 100).toDouble(),
          servingUnit: data['servingUnit'] ?? 'g',
          quantity: 1.0,
          mealType: null,
        );
      }).toList();
    } catch (e) {
      print('Error searching custom foods: $e');
      return [];
    }
  }

  /// Save a food item to Firestore custom_foods collection
  Future<void> _saveCustomFood(FoodItem food) async {
    try {
      await _firestore.collection('custom_foods').doc(food.id).set({
        'name': food.name,
        'nameLower': food.name.toLowerCase(),
        'calories': food.calories,
        'protein': food.protein,
        'carbs': food.carbs,
        'fat': food.fat,
        'servingSize': food.servingSize,
        'servingUnit': food.servingUnit,
        'source': 'openfoodfacts',
        'createdAt': FieldValue.serverTimestamp(),
        'usageCount': 0,
      }, SetOptions(merge: true));
    } catch (e) {
      print('Error saving custom food: $e');
    }
  }

  /// Get nutrition log for a specific date
  Future<DailyNutritionLog> getDailyLog(String userId, DateTime date) async {
    final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    
    try {
      final doc = await _firestore
          .collection('users')
          .doc(userId)
          .collection('nutrition')
          .doc(dateStr)
          .get();

      if (doc.exists) {
        return DailyNutritionLog.fromFirestore(doc);
      } else {
        return DailyNutritionLog.empty(date);
      }
    } catch (e) {
      print('Error fetching nutrition log: $e');
      return DailyNutritionLog.empty(date);
    }
  }

  /// Save nutrition log
  Future<void> saveDailyLog(String userId, DailyNutritionLog log) async {
    try {
      await _firestore
          .collection('users')
          .doc(userId)
          .collection('nutrition')
          .doc(log.id)
          .set(log.toMap());
    } catch (e) {
      print('Error saving nutrition log: $e');
      rethrow;
    }
  }
}
