import 'package:cloud_firestore/cloud_firestore.dart';

class FoodItem {
  final String id;
  final String name;
  final double calories; // kcal
  final double protein; // g
  final double carbs; // g
  final double fat; // g
  final double servingSize; // usually 100g or 1 unit
  final String servingUnit; // 'g', 'ml', 'slice', 'cup', etc.
  final double quantity; // multiplier of serving size (e.g., 1.5 servings)
  final double fiber; // g
  final double sugar; // g
  final double sodium; // mg
  final String? mealType; // 'Breakfast', 'Lunch', 'Dinner', 'Snack'

  FoodItem({
    required this.id,
    required this.name,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.fiber = 0.0,
    this.sugar = 0.0,
    this.sodium = 0.0,
    required this.servingSize,
    required this.servingUnit,
    this.quantity = 1.0,
    this.mealType,
  });

  double get totalCalories => calories * quantity;
  double get totalProtein => protein * quantity;
  double get totalCarbs => carbs * quantity;
  double get totalFat => fat * quantity;
  double get totalFiber => fiber * quantity;
  double get totalSugar => sugar * quantity;
  double get totalSodium => sodium * quantity;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
      'sugar': sugar,
      'sodium': sodium,
      'servingSize': servingSize,
      'servingUnit': servingUnit,
      'quantity': quantity,
      'mealType': mealType,
    };
  }

  factory FoodItem.fromMap(Map<String, dynamic> map) {
    return FoodItem(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      calories: (map['calories'] as num?)?.toDouble() ?? 0.0,
      protein: (map['protein'] as num?)?.toDouble() ?? 0.0,
      carbs: (map['carbs'] as num?)?.toDouble() ?? 0.0,
      fat: (map['fat'] as num?)?.toDouble() ?? 0.0,
      fiber: (map['fiber'] as num?)?.toDouble() ?? 0.0,
      sugar: (map['sugar'] as num?)?.toDouble() ?? 0.0,
      sodium: (map['sodium'] as num?)?.toDouble() ?? 0.0,
      servingSize: (map['servingSize'] as num?)?.toDouble() ?? 100.0,
      servingUnit: map['servingUnit'] ?? 'g',
      quantity: (map['quantity'] as num?)?.toDouble() ?? 1.0,
      mealType: map['mealType'],
    );
  }

  FoodItem copyWith({
    String? id,
    String? name,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    double? fiber,
    double? sugar,
    double? sodium,
    double? servingSize,
    String? servingUnit,
    double? quantity,
    String? mealType,
  }) {
    return FoodItem(
      id: id ?? this.id,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      fiber: fiber ?? this.fiber,
      sugar: sugar ?? this.sugar,
      sodium: sodium ?? this.sodium,
      servingSize: servingSize ?? this.servingSize,
      servingUnit: servingUnit ?? this.servingUnit,
      quantity: quantity ?? this.quantity,
      mealType: mealType ?? this.mealType,
    );
  }
}

class DailyNutritionLog {
  final String id; // usually date string YYYY-MM-DD
  final DateTime date;
  final List<FoodItem> items;
  final double totalCalories;
  final double totalProtein;
  final double totalCarbs;
  final double totalFat;
  final double totalFiber;
  final double totalSugar;
  final double totalSodium;
  final double waterIntake; // in liters

  DailyNutritionLog({
    required this.id,
    required this.date,
    required this.items,
    required this.totalCalories,
    required this.totalProtein,
    required this.totalCarbs,
    required this.totalFat,
    this.totalFiber = 0.0,
    this.totalSugar = 0.0,
    this.totalSodium = 0.0,
    this.waterIntake = 0.0,
  });

  factory DailyNutritionLog.empty(DateTime date) {
    final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return DailyNutritionLog(
      id: dateStr,
      date: date,
      items: [],
      totalCalories: 0,
      totalProtein: 0,
      totalCarbs: 0,
      totalFat: 0,
      totalFiber: 0,
      totalSugar: 0,
      totalSodium: 0,
      waterIntake: 0.0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'date': Timestamp.fromDate(date),
      'items': items.map((x) => x.toMap()).toList(),
      'totalCalories': totalCalories,
      'totalProtein': totalProtein,
      'totalCarbs': totalCarbs,
      'totalFat': totalFat,
      'totalFiber': totalFiber,
      'totalSugar': totalSugar,
      'totalSodium': totalSodium,
      'waterIntake': waterIntake,
    };
  }

  factory DailyNutritionLog.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final itemsList = (data['items'] as List<dynamic>?)
            ?.map((x) => FoodItem.fromMap(x as Map<String, dynamic>))
            .toList() ??
        [];

    return DailyNutritionLog(
      id: doc.id,
      date: (data['date'] as Timestamp).toDate(),
      items: itemsList,
      totalCalories: (data['totalCalories'] as num?)?.toDouble() ?? 0.0,
      totalProtein: (data['totalProtein'] as num?)?.toDouble() ?? 0.0,
      totalCarbs: (data['totalCarbs'] as num?)?.toDouble() ?? 0.0,
      totalFat: (data['totalFat'] as num?)?.toDouble() ?? 0.0,
      totalFiber: (data['totalFiber'] as num?)?.toDouble() ?? 0.0,
      totalSugar: (data['totalSugar'] as num?)?.toDouble() ?? 0.0,
      totalSodium: (data['totalSodium'] as num?)?.toDouble() ?? 0.0,
      waterIntake: (data['waterIntake'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
