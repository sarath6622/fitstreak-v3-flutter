import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/food_item.dart';
import '../models/user_profile.dart';
import '../services/nutrition_service.dart';

class NutritionProvider extends ChangeNotifier {
  final NutritionService _nutritionService = NutritionService();
  
  DailyNutritionLog? _todayLog;
  bool _isLoading = false;
  bool _isSearching = false;
  String? _error;

  // Dynamic Goals
  double _calorieGoal = 2000;
  double _proteinGoal = 150;
  double _carbsGoal = 250;
  double _fatGoal = 65;

  // Getters
  DailyNutritionLog? get todayLog => _todayLog;
  bool get isLoading => _isLoading;
  bool get isSearching => _isSearching;
  String? get error => _error;
  
  double get totalCalories => _todayLog?.totalCalories ?? 0;
  double get totalProtein => _todayLog?.totalProtein ?? 0;
  double get totalCarbs => _todayLog?.totalCarbs ?? 0;
  double get totalFat => _todayLog?.totalFat ?? 0;
  double get totalFiber => _todayLog?.totalFiber ?? 0;
  double get totalSugar => _todayLog?.totalSugar ?? 0;
  double get totalSodium => _todayLog?.totalSodium ?? 0;
  double get waterIntake => _todayLog?.waterIntake ?? 0;

  // Goal Getters
  double get calorieGoal => _calorieGoal;
  double get proteinGoal => _proteinGoal;
  double get carbsGoal => _carbsGoal;
  double get fatGoal => _fatGoal;

  double get breakfastCalories => _getCaloriesForMeal('Breakfast');
  double get lunchCalories => _getCaloriesForMeal('Lunch');
  double get dinnerCalories => _getCaloriesForMeal('Dinner');
  double get snackCalories => _getCaloriesForMeal('Snack');

  double _getCaloriesForMeal(String mealType) {
    if (_todayLog == null) return 0;
    return _todayLog!.items
        .where((item) => item.mealType == mealType)
        .fold(0, (sum, item) => sum + item.totalCalories);
  }

  Map<String, double> getMealMacros(String mealType) {
    if (_todayLog == null) {
      return {'calories': 0, 'protein': 0, 'carbs': 0, 'fat': 0};
    }
    
    final items = _todayLog!.items.where((item) => item.mealType == mealType);
    
    double calories = 0;
    double protein = 0;
    double carbs = 0;
    double fat = 0;
    
    for (var item in items) {
      calories += item.totalCalories;
      protein += item.totalProtein;
      carbs += item.totalCarbs;
      fat += item.totalFat;
    }
    
    return {
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
    };
  }

  /// Load today's nutrition log
  Future<void> loadTodayLog() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _isLoading = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      _todayLog = await _nutritionService.getDailyLog(user.uid, now);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a food item to today's log
  Future<void> addFoodItem(FoodItem item) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _todayLog == null) return;

    try {
      // Create new list of items
      final updatedItems = List<FoodItem>.from(_todayLog!.items)..add(item);
      
      // Calculate new totals
      double cals = 0, protein = 0, carbs = 0, fat = 0;
      double fiber = 0, sugar = 0, sodium = 0;
      
      for (var i in updatedItems) {
        cals += i.totalCalories;
        protein += i.totalProtein;
        carbs += i.totalCarbs;
        fat += i.totalFat;
        fiber += i.totalFiber;
        sugar += i.totalSugar;
        sodium += i.totalSodium;
      }

      // Create updated log
      final updatedLog = DailyNutritionLog(
        id: _todayLog!.id,
        date: _todayLog!.date,
        items: updatedItems,
        totalCalories: cals,
        totalProtein: protein,
        totalCarbs: carbs,
        totalFat: fat,
        totalFiber: fiber,
        totalSugar: sugar,
        totalSodium: sodium,
        waterIntake: _todayLog!.waterIntake,
      );

      // Save to Firestore
      await _nutritionService.saveDailyLog(user.uid, updatedLog);
      
      // Update local state
      _todayLog = updatedLog;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Remove a food item from today's log
  Future<void> removeFoodItem(int index) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _todayLog == null) return;

    try {
      final updatedItems = List<FoodItem>.from(_todayLog!.items)..removeAt(index);
      
      // Calculate new totals
      double cals = 0, protein = 0, carbs = 0, fat = 0;
      double fiber = 0, sugar = 0, sodium = 0;
      
      for (var i in updatedItems) {
        cals += i.totalCalories;
        protein += i.totalProtein;
        carbs += i.totalCarbs;
        fat += i.totalFat;
        fiber += i.totalFiber;
        sugar += i.totalSugar;
        sodium += i.totalSodium;
      }

      final updatedLog = DailyNutritionLog(
        id: _todayLog!.id,
        date: _todayLog!.date,
        items: updatedItems,
        totalCalories: cals,
        totalProtein: protein,
        totalCarbs: carbs,
        totalFat: fat,
      );

      await _nutritionService.saveDailyLog(user.uid, updatedLog);
      _todayLog = updatedLog;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
  
  /// Search for food
  Future<List<FoodItem>> searchFood(String query) async {
    _isSearching = true;
    notifyListeners();
    
    try {
      final results = await _nutritionService.searchFood(query);
      return results;
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  /// Calculate daily nutrition goals based on user profile
  void calculateDailyGoals(UserProfile profile) {
    if (profile.weight == null || profile.height == null || profile.dateOfBirth == null) {
      return; // Keep defaults if data missing
    }

    final weight = profile.weight!;
    final height = profile.height!;
    final age = profile.age ?? 25;
    final isMale = profile.gender == 'Male';

    // 1. Calculate BMR (Mifflin-St Jeor)
    double bmr;
    if (isMale) {
      bmr = (10 * weight) + (6.25 * height) - (5 * age) + 5;
    } else {
      bmr = (10 * weight) + (6.25 * height) - (5 * age) - 161;
    }

    // 2. Calculate TDEE (Activity Factor)
    // Simplified mapping based on weeklyWorkoutGoal
    double activityFactor = 1.2; // Sedentary
    final workouts = profile.weeklyWorkoutGoal ?? 3;
    
    if (workouts >= 6) {
      activityFactor = 1.725; // Very Active
    } else if (workouts >= 4) activityFactor = 1.55; // Moderately Active
    else if (workouts >= 1) activityFactor = 1.375; // Lightly Active

    double tdee = bmr * activityFactor;

    // 3. Adjust for Goal
    final goal = profile.primaryGoal ?? 'Maintain';
    if (goal.contains('Lose') || goal.contains('Cut')) {
      tdee -= 500;
    } else if (goal.contains('Gain') || goal.contains('Bulk')) {
      tdee += 300;
    }

    _calorieGoal = tdee;

    // 4. Calculate Macros
    // Protein: 2g per kg of body weight
    _proteinGoal = weight * 2.0;
    
    // Fat: 0.8g per kg of body weight
    _fatGoal = weight * 0.8;

    // Carbs: Remaining calories (Protein = 4kcal/g, Fat = 9kcal/g, Carbs = 4kcal/g)
    final proteinCals = _proteinGoal * 4;
    final fatCals = _fatGoal * 9;
    final remainingCals = _calorieGoal - proteinCals - fatCals;
    
    _carbsGoal = (remainingCals / 4).clamp(0, 1000); // Ensure non-negative

    notifyListeners();
  }

  /// Update water intake
  Future<void> updateWaterIntake(double amount) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || _todayLog == null) return;

    try {
      final newWater = (_todayLog!.waterIntake + amount).clamp(0.0, 10.0); // Max 10L safety cap

      final updatedLog = DailyNutritionLog(
        id: _todayLog!.id,
        date: _todayLog!.date,
        items: _todayLog!.items,
        totalCalories: _todayLog!.totalCalories,
        totalProtein: _todayLog!.totalProtein,
        totalCarbs: _todayLog!.totalCarbs,
        totalFat: _todayLog!.totalFat,
        waterIntake: newWater,
      );

      await _nutritionService.saveDailyLog(user.uid, updatedLog);
      _todayLog = updatedLog;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  /// Get smart food suggestions based on missing macros
  Future<List<FoodItem>> getSuggestions() async {
    if (_todayLog == null) return [];

    // Identify the biggest gap
    final proteinGap = _proteinGoal - totalProtein;
    final carbsGap = _carbsGoal - totalCarbs;
    final fatGap = _fatGoal - totalFat;

    String targetMacro = '';
    if (proteinGap > 20 && proteinGap > carbsGap && proteinGap > fatGap) {
      targetMacro = 'protein';
    } else if (carbsGap > 30 && carbsGap > proteinGap && carbsGap > fatGap) {
      targetMacro = 'carbs';
    } else if (fatGap > 10) {
      targetMacro = 'fat';
    } else {
      return []; // On track
    }

    // Search for foods high in that macro
    // Note: In a real app, this would query the DB. Here we filter the local list via service.
    // Since service search is string based, we'll just get a few known items for now or
    // we can add a method to service to get high-macro foods.
    // For simplicity, let's just return hardcoded suggestions based on the gap.
    
    if (targetMacro == 'protein') {
      return [
        FoodItem(id: 'greek_yogurt', name: 'Greek Yogurt', calories: 59, protein: 10, carbs: 3.6, fat: 0.4, servingSize: 100, servingUnit: 'g'),
        FoodItem(id: 'chicken_breast', name: 'Chicken Breast', calories: 165, protein: 31, carbs: 0, fat: 3.6, servingSize: 100, servingUnit: 'g'),
      ];
    } else if (targetMacro == 'carbs') {
      return [
        FoodItem(id: 'oats', name: 'Oats', calories: 389, protein: 16.9, carbs: 66, fat: 6.9, servingSize: 100, servingUnit: 'g'),
        FoodItem(id: 'banana', name: 'Banana', calories: 105, protein: 1.3, carbs: 27, fat: 0.3, servingSize: 1, servingUnit: 'medium'),
      ];
    } else if (targetMacro == 'fat') {
      return [
        FoodItem(id: 'almonds', name: 'Almonds', calories: 579, protein: 21, carbs: 22, fat: 50, servingSize: 100, servingUnit: 'g'),
        FoodItem(id: 'avocado', name: 'Avocado', calories: 160, protein: 2, carbs: 8.5, fat: 14.7, servingSize: 100, servingUnit: 'g'),
      ];
    }
    
    return [];
  }
}
