import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/nutrition_provider.dart';
import '../providers/user_profile_provider.dart';
import '../models/food_item.dart';
import '../services/barcode_service.dart';
import 'barcode_scanner_screen.dart';

class DietTrackingScreen extends StatefulWidget {
  const DietTrackingScreen({super.key});

  @override
  State<DietTrackingScreen> createState() => _DietTrackingScreenState();
}

class _DietTrackingScreenState extends State<DietTrackingScreen> {
  @override
  void initState() {
    super.initState();
    // Load today's log when screen opens
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NutritionProvider>().loadTodayLog();
      final userProfile = context.read<UserProfileProvider>().userProfile;
      if (userProfile != null) {
        context.read<NutritionProvider>().calculateDailyGoals(userProfile);
      } else {
        // If profile isn't loaded yet, try loading it then calculating
        context.read<UserProfileProvider>().loadUserProfile().then((_) {
          final profile = context.read<UserProfileProvider>().userProfile;
          if (profile != null) {
            context.read<NutritionProvider>().calculateDailyGoals(profile);
          }
        });
      }
    });
  }

  void _showAddFoodSheet(BuildContext context, {String? initialMealType}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddFoodSheet(initialMealType: initialMealType),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? Colors.black : Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Diet Tracking',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: isDark ? Colors.white : Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Color(0xFF7C3AED)),
            onPressed: () => _showAddFoodSheet(context),
          ),
        ],
      ),
      body: Consumer<NutritionProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF7C3AED)));
          }

          final log = provider.todayLog;
          if (log == null) {
            return const Center(child: Text('Could not load nutrition data'));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Summary Card
                // Summary Card
                _buildSummaryCard(context, provider, isDark),
                const SizedBox(height: 24),

                // Smart Coach
                _buildSmartCoachCard(context, provider, isDark),
                const SizedBox(height: 24),

                // Water Tracker
                _buildWaterTracker(context, provider, isDark),
                const SizedBox(height: 24),

                // Micronutrients
                _buildMicronutrientCard(context, provider, isDark),
                const SizedBox(height: 24),
                
                // Meal Grid
                _buildMealGrid(context, provider, isDark),
                const SizedBox(height: 32),
                
                // Food List Header
                  if (log.items.isNotEmpty) ...[
                    Text(
                      'Today\'s Log',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._buildGroupedFoodList(context, log.items, provider, isDark),
                  ],
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddFoodSheet(context),
        backgroundColor: const Color(0xFF7C3AED),
        icon: const Icon(Icons.add),
        label: const Text('Add Food'),
      ),
    );
  }

  List<Widget> _buildGroupedFoodList(BuildContext context, List<FoodItem> items, NutritionProvider provider, bool isDark) {
    final mealTypes = ['Breakfast', 'Morning Snack', 'Lunch', 'Evening Snack', 'Dinner'];
    final List<Widget> widgets = [];

    // Map items to their original indices to ensure deletion works correctly
    final indexedItems = items.asMap().entries.toList();

    for (final mealType in mealTypes) {
      final mealEntries = indexedItems.where((entry) => entry.value.mealType == mealType).toList();
      
      if (mealEntries.isNotEmpty) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12, top: 8),
            child: Text(
              mealType,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[300] : Colors.grey[800],
              ),
            ),
          ),
        );
        
        for (final entry in mealEntries) {
          widgets.add(_buildFoodItemTile(context, entry.value, entry.key, provider, isDark));
        }
      }
    }
    
    // Handle items with unknown meal types (if any)
    final unknownEntries = indexedItems.where((entry) => !mealTypes.contains(entry.value.mealType)).toList();
    if (unknownEntries.isNotEmpty) {
       widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12, top: 8),
            child: Text(
              'Other',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.grey[300] : Colors.grey[800],
              ),
            ),
          ),
        );
        for (final entry in unknownEntries) {
          widgets.add(_buildFoodItemTile(context, entry.value, entry.key, provider, isDark));
        }
    }

    return widgets;
  }

  Widget _buildSummaryCard(BuildContext context, NutritionProvider provider, bool isDark) {
    // Goals from provider
    final calorieGoal = provider.calorieGoal;
    final proteinGoal = provider.proteinGoal;
    final carbsGoal = provider.carbsGoal;
    final fatGoal = provider.fatGoal;

    final totalCals = provider.totalCalories;
    final remainingCals = calorieGoal - totalCals;
    final progress = (totalCals / calorieGoal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.15),
            blurRadius: 30,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Circular Calorie Tracker
          Stack(
            alignment: Alignment.center,
            children: [
              // Background Circle
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: 1.0,
                  strokeWidth: 12,
                  color: isDark ? Colors.grey[800] : Colors.grey[100],
                ),
              ),
              // Progress Circle
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 12,
                  color: const Color(0xFF7C3AED),
                  backgroundColor: Colors.transparent,
                  strokeCap: StrokeCap.round,
                ),
              ),
              // Center Text
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.local_fire_department_rounded, color: Color(0xFF7C3AED), size: 28),
                  const SizedBox(height: 4),
                  Text(
                    remainingCals.toStringAsFixed(0),
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                      height: 1.0,
                    ),
                  ),
                  Text(
                    'Kcal Left',
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 32),

          // Macros Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMacroItem('Protein', provider.totalProtein, proteinGoal, const Color(0xFF00E5FF), isDark),
              _buildMacroItem('Carbs', provider.totalCarbs, carbsGoal, const Color(0xFFFF2E93), isDark),
              _buildMacroItem('Fat', provider.totalFat, fatGoal, const Color(0xFFFFD600), isDark),
            ],
          ),
        ],
      ),
    ).animate().fadeIn().scale(delay: 100.ms);
  }

  Widget _buildSmartCoachCard(BuildContext context, NutritionProvider provider, bool isDark) {
    return FutureBuilder<List<FoodItem>>(
      future: provider.getSuggestions(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox.shrink();

        final suggestions = snapshot.data!;
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: isDark 
                  ? [const Color(0xFF2C2C2C), const Color(0xFF1E1E1E)]
                  : [const Color(0xFFE3F2FD), Colors.white],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: const Color(0xFF2196F3).withValues(alpha: 0.3),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2196F3).withValues(alpha: 0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2196F3).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.smart_toy_rounded, color: Color(0xFF2196F3)),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Smart Coach Suggestions',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'To hit your goals, try adding:',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: suggestions.map((item) => Chip(
                  avatar: const Icon(Icons.add_circle_outline, size: 18, color: Color(0xFF2196F3)),
                  label: Text(item.name),
                  backgroundColor: isDark ? Colors.black26 : Colors.white,
                  labelStyle: TextStyle(
                    color: isDark ? Colors.white : Colors.black87,
                    fontSize: 12,
                  ),
                  side: BorderSide(color: const Color(0xFF2196F3).withValues(alpha: 0.3)),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                )).toList(),
              ),
            ],
          ),
        ).animate().fadeIn().slideX();
      },
    );
  }

  Widget _buildMicronutrientCard(BuildContext context, NutritionProvider provider, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey[200]!,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Micronutrients',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMicroItem('Fiber', '${provider.totalFiber.toStringAsFixed(1)}g', Icons.grass, Colors.green, isDark),
              _buildMicroItem('Sugar', '${provider.totalSugar.toStringAsFixed(1)}g', Icons.cookie, Colors.orange, isDark),
              _buildMicroItem('Sodium', '${provider.totalSodium.toStringAsFixed(0)}mg', Icons.grain, Colors.blueGrey, isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMicroItem(String label, String value, IconData icon, Color color, bool isDark) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildWaterTracker(BuildContext context, NutritionProvider provider, bool isDark) {
    final waterIntake = provider.waterIntake;
    const waterGoal = 3.0; // Liters (hardcoded goal for now)
    final progress = (waterIntake / waterGoal).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFF2196F3).withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.water_drop, color: Color(0xFF2196F3)),
                  const SizedBox(width: 8),
                  Text(
                    'Hydration',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                ],
              ),
              Text(
                '${waterIntake.toStringAsFixed(1)} / ${waterGoal.toStringAsFixed(1)} L',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: isDark ? Colors.grey[800] : Colors.blue[50],
              color: const Color(0xFF2196F3),
              minHeight: 12,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildWaterButton(context, provider, -0.25, Icons.remove, isDark),
              _buildWaterButton(context, provider, 0.25, Icons.add, isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWaterButton(BuildContext context, NutritionProvider provider, double amount, IconData icon, bool isDark) {
    return InkWell(
      onTap: () => provider.updateWaterIntake(amount),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2C2C2C) : Colors.blue[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFF2196F3).withValues(alpha: 0.3),
          ),
        ),
        child: Icon(icon, color: const Color(0xFF2196F3)),
      ),
    );
  }

  Widget _buildMacroItem(String label, double current, double goal, Color color, bool isDark) {
    final progress = (current / goal).clamp(0.0, 1.0);
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isDark ? Colors.grey[400] : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 8),
        Stack(
          alignment: Alignment.centerLeft,
          children: [
            Container(
              width: 60,
              height: 6,
              decoration: BoxDecoration(
                color: isDark ? Colors.grey[800] : Colors.grey[200],
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            Container(
              width: 60 * progress,
              height: 6,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(3),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.5),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          '${current.toInt()}g',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : Colors.black,
          ),
        ),
      ],
    );
  }



  Widget _buildFoodItemTile(BuildContext context, FoodItem item, int index, NutritionProvider provider, bool isDark) {
    return Dismissible(
      key: Key('${item.id}_$index'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete, color: Colors.red),
      ),
      onDismissed: (_) {
        provider.removeFoodItem(index);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey[200]!,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.restaurant, size: 20, color: Color(0xFF7C3AED)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: isDark ? Colors.white : Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${item.quantity} x ${item.servingSize}${item.servingUnit} • ${item.totalCalories.toStringAsFixed(0)} kcal',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${item.totalProtein.toStringAsFixed(1)}g P',
                  style: const TextStyle(fontSize: 10, color: Color(0xFF00E5FF)),
                ),
                Text(
                  '${item.totalCarbs.toStringAsFixed(1)}g C',
                  style: const TextStyle(fontSize: 10, color: Color(0xFFFF2E93)),
                ),
                Text(
                  '${item.totalFat.toStringAsFixed(1)}g F',
                  style: const TextStyle(fontSize: 10, color: Color(0xFFFFD600)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMealGrid(BuildContext context, NutritionProvider provider, bool isDark) {
    final meals = [
      'Breakfast',
      'Morning Snack',
      'Lunch',
      'Evening Snack',
      'Dinner',
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cardWidth = (width - 16) / 2; // 2 columns with 16px gap

        return Wrap(
          spacing: 16,
          runSpacing: 16,
          children: meals.map((meal) {
            final macros = provider.getMealMacros(meal);
            final hasData = macros['calories']! > 0;

            return GestureDetector(
              onTap: () => _showAddFoodSheet(context, initialMealType: meal),
              child: Container(
                width: cardWidth,
                height: 120, // Fixed height for consistency
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey[200]!,
                    width: 1,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!hasData) ...[
                      Icon(Icons.add, color: isDark ? Colors.grey[600] : Colors.grey[400]),
                      const SizedBox(height: 8),
                      Text(
                        meal,
                        style: TextStyle(
                          color: isDark ? Colors.grey[400] : Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ] else ...[
                      Text(
                        meal,
                        style: TextStyle(
                          color: isDark ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${macros['calories']!.toStringAsFixed(0)} kcal',
                        style: const TextStyle(
                          color: Color(0xFF7C3AED),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildMiniMacro('P', macros['protein']!, const Color(0xFF00E5FF)),
                          const SizedBox(width: 8),
                          _buildMiniMacro('C', macros['carbs']!, const Color(0xFFFF2E93)),
                          const SizedBox(width: 8),
                          _buildMiniMacro('F', macros['fat']!, const Color(0xFFFFD600)),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildMiniMacro(String label, double value, Color color) {
    return Row(
      children: [
        Text(
          label,
          style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold),
        ),
        const SizedBox(width: 2),
        Text(
          value.toStringAsFixed(0),
          style: TextStyle(color: Colors.grey[500], fontSize: 10),
        ),
      ],
    );
  }

  // ... existing _buildSummaryCard ...
  // ... existing _buildSegment ...
  // ... existing _buildMacroProgress ...
  // ... existing _buildFoodItemTile ...
}

class AddFoodSheet extends StatefulWidget {
  final String? initialMealType;
  const AddFoodSheet({super.key, this.initialMealType});

  @override
  State<AddFoodSheet> createState() => _AddFoodSheetState();
}

class _AddFoodSheetState extends State<AddFoodSheet> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController(text: '100');
  
  String? _selectedMealType;
  FoodItem? _selectedFood;
  List<FoodItem> _searchResults = [];
  bool _isSearching = false;
  String _selectedMeasure = 'Grams'; // Default measure

  final List<String> _mealTypes = ['Breakfast', 'Morning Snack', 'Lunch', 'Evening Snack', 'Dinner'];
  final List<String> _measures = ['Grams', 'Servings'];

  @override
  void initState() {
    super.initState();
    if (widget.initialMealType != null) {
      _selectedMealType = widget.initialMealType;
    }
  }

  void _search(String query) async {
    if (query.isEmpty) {
      setState(() => _searchResults = []);
      return;
    }

    setState(() => _isSearching = true);
    
    final results = await context.read<NutritionProvider>().searchFood(query);
    
    if (mounted) {
      setState(() {
        _searchResults = results;
        _isSearching = false;
      });
    }
  }

  void _selectFood(FoodItem item) {
    setState(() {
      _selectedFood = item;
      _searchController.text = item.name;
      _searchResults = []; // Hide results
      
      // Reset quantity based on measure
      if (_selectedMeasure == 'Grams') {
        _quantityController.text = item.servingSize.toStringAsFixed(0);
      } else {
        _quantityController.text = '1';
      }
    });
  }

  void _addFood() {
    if (_selectedFood == null || _selectedMealType == null) return;

    final quantityVal = double.tryParse(_quantityController.text) ?? 0;
    if (quantityVal <= 0) return;

    double finalQuantity = 1.0;
    
    if (_selectedMeasure == 'Grams') {
      if (_selectedFood!.servingUnit == 'g' || _selectedFood!.servingUnit == 'ml') {
        finalQuantity = quantityVal / _selectedFood!.servingSize;
      } else {
        finalQuantity = quantityVal / _selectedFood!.servingSize; 
      }
    } else {
      // Servings
      finalQuantity = quantityVal;
    }

    final itemToAdd = _selectedFood!.copyWith(
      quantity: finalQuantity,
      mealType: _selectedMealType,
    );

    context.read<NutritionProvider>().addFoodItem(itemToAdd);
    Navigator.pop(context);
  }

  void _scanBarcode() async {
    try {
      // Navigate to barcode scanner screen
      final String? barcode = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (context) => const BarcodeScannerScreen(),
        ),
      );

      if (barcode == null || !mounted) return;

      // Show loading dialog while searching
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark 
                  ? const Color(0xFF1E1E1E) 
                  : Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(color: Color(0xFF7C3AED)),
                const SizedBox(height: 20),
                const Text(
                  'Looking up product...',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(
                  'Barcode: $barcode',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      // Search for the product using Open Food Facts API
      final barcodeService = BarcodeService();
      final product = await barcodeService.searchByBarcode(barcode);
      
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog

      if (product != null && mounted) {
        // Product found via barcode API
        _selectFood(product);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Product found: ${product.name}'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else if (mounted) {
        // Product not found in barcode database
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Product not found in barcode database.\nTry searching manually by name.'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 4),
            action: SnackBarAction(
              label: 'Search',
              textColor: Colors.white,
              onPressed: () {
                // Clear the search and let user type
                _searchController.clear();
                // Focus on search field (optional, requires FocusNode)
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context); // Close loading dialog if still open
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error scanning barcode: ${e.toString()}'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    const primaryColor = Color(0xFF7C3AED);

    // Calculate nutrients for preview
    double previewCalories = 0;
    double previewProtein = 0;
    double previewCarbs = 0;
    double previewFat = 0;

    if (_selectedFood != null) {
      final q = double.tryParse(_quantityController.text) ?? 0;
      double multiplier = 1.0;
      if (_selectedMeasure == 'Grams' && (_selectedFood!.servingUnit == 'g' || _selectedFood!.servingUnit == 'ml')) {
        multiplier = q / _selectedFood!.servingSize;
      } else {
        multiplier = q;
      }
      
      previewCalories = _selectedFood!.calories * multiplier;
      previewProtein = _selectedFood!.protein * multiplier;
      previewCarbs = _selectedFood!.carbs * multiplier;
      previewFat = _selectedFood!.fat * multiplier;
    }

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(), // Dismiss keyboard on tap outside
      child: NotificationListener<ScrollNotification>(
        onNotification: (notification) {
          // Dismiss keyboard when scrolling
          if (notification is ScrollStartNotification) {
            FocusScope.of(context).unfocus();
          }
          return false;
        },
        child: Container(
          height: MediaQuery.of(context).size.height * 0.85,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF121212) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Add Food',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Meal Type Selector
                  const Text('Select meal type', style: TextStyle(fontSize: 14, color: Colors.grey)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E1E1E) : Colors.grey[100],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedMealType,
                        hint: const Text('-- Select meal type --'),
                        isExpanded: true,
                        dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                        items: _mealTypes.map((type) {
                          return DropdownMenuItem(
                            value: type,
                            child: Text(type),
                          );
                        }).toList(),
                        onChanged: (value) => setState(() => _selectedMealType = value),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: _search,
                    enabled: _selectedMealType != null,
                    decoration: InputDecoration(
                      hintText: _selectedMealType == null 
                          ? 'Select a meal type first...' 
                          : 'Search for food (e.g. Chicken)',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.qr_code_scanner),
                        onPressed: _selectedMealType == null ? null : _scanBarcode,
                        tooltip: 'Scan Barcode',
                      ),
                      filled: true,
                      fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                          color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                        ),
                      ),
                    ),
                  ),

                  // Loading Indicator for API Search
                  if (_isSearching && _searchResults.isEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 16),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF7C3AED),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Searching food database...',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Checking Open Food Facts API',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Search Results List (Overlay or inline)
                  if (_searchResults.isNotEmpty)
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2C2C2C) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: _searchResults.length,
                        itemBuilder: (context, index) {
                          final item = _searchResults[index];
                          return ListTile(
                            title: Text(item.name),
                            subtitle: Text('${item.calories} kcal / ${item.servingSize}${item.servingUnit}'),
                            onTap: () => _selectFood(item),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 20),

                  // Quantity and Measure Row
                  Row(
                    children: [
                      // Quantity Input
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Quantity', style: TextStyle(fontSize: 14, color: Colors.grey)),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _quantityController,
                              keyboardType: TextInputType.number,
                              onChanged: (_) => setState(() {}), // Trigger rebuild for preview
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: isDark ? const Color(0xFF1E1E1E) : Colors.grey[100],
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Measure Selector
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Measure', style: TextStyle(fontSize: 14, color: Colors.grey)),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16),
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF1E1E1E) : Colors.grey[100],
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isDark ? Colors.grey[800]! : Colors.grey[300]!,
                                ),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<String>(
                                  value: _selectedMeasure,
                                  isExpanded: true,
                                  dropdownColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                                  items: _measures.map((m) {
                                    return DropdownMenuItem(
                                      value: m,
                                      child: Text(m),
                                    );
                                  }).toList(),
                                  onChanged: (value) => setState(() {
                                    _selectedMeasure = value!;
                                    // Auto-adjust quantity text if switching
                                    if (_selectedFood != null) {
                                      if (value == 'Grams') {
                                        _quantityController.text = _selectedFood!.servingSize.toStringAsFixed(0);
                                      } else {
                                        _quantityController.text = '1';
                                      }
                                    }
                                  }),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // Nutrient Preview
                  if (_selectedFood == null)
                    Center(
                      child: Column(
                        children: [
                          Icon(Icons.restaurant_menu, size: 48, color: Colors.grey[800]),
                          const SizedBox(height: 16),
                          Text(
                            'Select food to see nutrients',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: primaryColor.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            _selectedFood!.name,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildNutrientPreview('Calories', previewCalories.toStringAsFixed(0), 'kcal', const Color(0xFFFF9800)),
                              _buildNutrientPreview('Protein', previewProtein.toStringAsFixed(1), 'g', const Color(0xFF4CAF50)),
                              _buildNutrientPreview('Carbs', previewCarbs.toStringAsFixed(1), 'g', const Color(0xFF2196F3)),
                              _buildNutrientPreview('Fat', previewFat.toStringAsFixed(1), 'g', const Color(0xFFF44336)),
                            ],
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: isDark ? const Color(0xFF2C2C2C) : Colors.grey[200],
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                      'Cancel',
                      style: TextStyle(color: isDark ? Colors.white : Colors.black),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: (_selectedFood != null && _selectedMealType != null) ? _addFood : null,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      disabledBackgroundColor: primaryColor.withValues(alpha: 0.3),
                    ),
                    child: const Text(
                      'Add Food',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
      ),
    );
  }

  Widget _buildNutrientPreview(String label, String value, String unit, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
        ),
        Text(unit, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}
