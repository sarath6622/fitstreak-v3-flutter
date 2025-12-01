import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../providers/user_profile_provider.dart';
import '../providers/theme_provider.dart';
import '../theme/app_theme.dart';
import '../models/body_measurements.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../widgets/interactive_measurement_input.dart';

class BodyMeasurementsScreen extends StatefulWidget {
  const BodyMeasurementsScreen({super.key});

  @override
  State<BodyMeasurementsScreen> createState() => _BodyMeasurementsScreenState();
}

class _BodyMeasurementsScreenState extends State<BodyMeasurementsScreen> {
  String _selectedMetric = 'weight';
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProfileProvider>(context, listen: false).loadMeasurements();
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final profileProvider = Provider.of<UserProfileProvider>(context);
    final isDark = themeProvider.isDarkMode;
    final measurements = profileProvider.measurements;

    return Scaffold(
      backgroundColor: isDark ? AppTheme.darkBgStart : AppTheme.lightBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: isDark ? AppTheme.textPrimary : AppTheme.lightText),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Body Measurements',
          style: TextStyle(
            color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded, color: AppTheme.deepPurple),
            onPressed: () => _showAddMeasurementDialog(context),
          ),
        ],
      ),
      body: measurements.isEmpty
          ? _buildEmptyState(isDark)
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Metric Selector
                  _buildMetricSelector(isDark),
                  
                  const SizedBox(height: 24),
                  
                  // Progress Chart
                  _buildProgressChart(measurements, isDark),
                  
                  const SizedBox(height: 32),
                  
                  // Latest Measurement Card
                  _buildLatestMeasurement(measurements.first, isDark),
                  
                  const SizedBox(height: 24),
                  
                  // History Section
                  Row(
                    children: [
                      Icon(Icons.history_rounded, color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Measurement History',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // History List
                  ...measurements.map((measurement) => _buildHistoryCard(measurement, isDark)),
                ],
              ),
            ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: const BoxDecoration(
              gradient: AppTheme.purpleGradient,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.straighten_rounded, size: 64, color: Colors.white),
          ),
          const SizedBox(height: 24),
          Text(
            'No Measurements Yet',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Track your body measurements monthly\nto see your progress over time',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () => _showAddMeasurementDialog(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add First Measurement'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.deepPurple,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricSelector(bool isDark) {
    final metrics = {
      'weight': 'Weight',
      'chest': 'Chest',
      'waist': 'Waist',
      'hips': 'Hips',
      'arms': 'Arms',
      'thighs': 'Thighs',
    };

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: metrics.entries.map((entry) {
          final isSelected = _selectedMetric == entry.key;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(entry.value),
              selected: isSelected,
              onSelected: (selected) {
                setState(() => _selectedMetric = entry.key);
              },
              selectedColor: AppTheme.deepPurple.withValues(alpha: 0.2),
              checkmarkColor: AppTheme.deepPurple,
              backgroundColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200,
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.deepPurple : (isDark ? AppTheme.textPrimary : AppTheme.lightText),
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProgressChart(List<BodyMeasurements> measurements, bool isDark) {
    final data = measurements.reversed.take(6).toList();
    final spots = <FlSpot>[];
    
    for (int i = 0; i < data.length; i++) {
      final measurement = data[i];
      double? value;
      
      switch (_selectedMetric) {
        case 'weight':
          value = measurement.weight;
          break;
        case 'chest':
          value = measurement.chest;
          break;
        case 'waist':
          value = measurement.waist;
          break;
        case 'hips':
          value = measurement.hips;
          break;
        case 'arms':
          value = measurement.arms;
          break;
        case 'thighs':
          value = measurement.thighs;
          break;
      }
      
      if (value != null) {
        spots.add(FlSpot(i.toDouble(), value));
      }
    }

    if (spots.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Center(
          child: Text(
            'No data for $_selectedMetric',
            style: TextStyle(
              color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
            ),
          ),
        ),
      );
    }

    final minValue = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    final maxValue = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final change = spots.last.y - spots.first.y;
    final changePercent = (change / spots.first.y * 100).abs();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [Colors.white.withValues(alpha: 0.1), Colors.white.withValues(alpha: 0.05)]
              : [Colors.white, Colors.grey.shade50],
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.1),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${spots.last.y.toStringAsFixed(1)} ${_selectedMetric == 'weight' ? 'kg' : 'cm'}',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        change >= 0 ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                        color: change >= 0 ? AppTheme.softMint : AppTheme.energeticCoral,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${change >= 0 ? '+' : ''}${change.toStringAsFixed(1)} (${changePercent.toStringAsFixed(1)}%)',
                        style: TextStyle(
                          fontSize: 12,
                          color: change >= 0 ? AppTheme.softMint : AppTheme.energeticCoral,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 150,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: (maxValue - minValue) / 4,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.1),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toStringAsFixed(0),
                          style: TextStyle(
                            fontSize: 10,
                            color: isDark ? AppTheme.textTertiary : AppTheme.lightTextSecondary,
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= 0 && value.toInt() < data.length) {
                          final date = data[value.toInt()].date;
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              DateFormat('MMM').format(date),
                              style: TextStyle(
                                fontSize: 10,
                                color: isDark ? AppTheme.textTertiary : AppTheme.lightTextSecondary,
                              ),
                            ),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                minY: minValue - 5,
                maxY: maxValue + 5,
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    gradient: AppTheme.purpleGradient,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 4,
                          color: AppTheme.deepPurple,
                          strokeWidth: 2,
                          strokeColor: Colors.white,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppTheme.deepPurple.withValues(alpha: 0.3),
                          AppTheme.deepPurple.withValues(alpha: 0.0),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildLatestMeasurement(BodyMeasurements measurement, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppTheme.blueGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.vibrantBlue.withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Latest Measurement',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                DateFormat('MMM dd, yyyy').format(measurement.date),
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.2,
            children: [
              if (measurement.weight != null)
                _buildMeasurementTile('Weight', '${measurement.weight!.toStringAsFixed(1)} kg', Icons.monitor_weight_rounded),
              if (measurement.chest != null)
                _buildMeasurementTile('Chest', '${measurement.chest!.toStringAsFixed(1)} cm', Icons.accessibility_rounded),
              if (measurement.waist != null)
                _buildMeasurementTile('Waist', '${measurement.waist!.toStringAsFixed(1)} cm', Icons.accessibility_new_rounded),
              if (measurement.hips != null)
                _buildMeasurementTile('Hips', '${measurement.hips!.toStringAsFixed(1)} cm', Icons.accessibility_rounded),
              if (measurement.arms != null)
                _buildMeasurementTile('Arms', '${measurement.arms!.toStringAsFixed(1)} cm', Icons.fitness_center_rounded),
              if (measurement.thighs != null)
                _buildMeasurementTile('Thighs', '${measurement.thighs!.toStringAsFixed(1)} cm', Icons.directions_run_rounded),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms, delay: 100.ms).slideY(begin: 0.2, end: 0);
  }

  Widget _buildMeasurementTile(String label, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryCard(BodyMeasurements measurement, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [Colors.white.withValues(alpha: 0.1), Colors.white.withValues(alpha: 0.05)]
              : [Colors.white, Colors.grey.shade50],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.1),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                DateFormat('MMMM dd, yyyy').format(measurement.date),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded, color: AppTheme.energeticCoral, size: 20),
                onPressed: () => _deleteMeasurement(measurement.id),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              if (measurement.weight != null)
                _buildMeasurementChip('Weight: ${measurement.weight!.toStringAsFixed(1)} kg', isDark),
              if (measurement.chest != null)
                _buildMeasurementChip('Chest: ${measurement.chest!.toStringAsFixed(1)} cm', isDark),
              if (measurement.waist != null)
                _buildMeasurementChip('Waist: ${measurement.waist!.toStringAsFixed(1)} cm', isDark),
              if (measurement.hips != null)
                _buildMeasurementChip('Hips: ${measurement.hips!.toStringAsFixed(1)} cm', isDark),
              if (measurement.arms != null)
                _buildMeasurementChip('Arms: ${measurement.arms!.toStringAsFixed(1)} cm', isDark),
              if (measurement.thighs != null)
                _buildMeasurementChip('Thighs: ${measurement.thighs!.toStringAsFixed(1)} cm', isDark),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementChip(String text, bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary,
        ),
      ),
    );
  }

  void _showAddMeasurementDialog(BuildContext context) {
    final profileProvider = Provider.of<UserProfileProvider>(context, listen: false);
    final latest = profileProvider.measurements.isNotEmpty ? profileProvider.measurements.first : null;
    
    double? weight = latest?.weight;
    double? chest = latest?.chest;
    double? waist = latest?.waist;
    double? hips = latest?.hips;
    double? arms = latest?.arms;
    double? thighs = latest?.thighs;

    final isDark = Theme.of(context).brightness == Brightness.dark;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark ? AppTheme.surfaceDark : Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Add Measurement',
          style: TextStyle(
            color: isDark ? AppTheme.textPrimary : AppTheme.lightText,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InteractiveMeasurementInput(
                  label: 'Weight',
                  unit: 'kg',
                  icon: Icons.monitor_weight_rounded,
                  lastValue: latest?.weight,
                  min: 30,
                  max: 200,
                  onChanged: (val) => weight = val,
                ),
                InteractiveMeasurementInput(
                  label: 'Chest',
                  unit: 'cm',
                  icon: Icons.accessibility_rounded,
                  lastValue: latest?.chest,
                  min: 50,
                  max: 200,
                  onChanged: (val) => chest = val,
                ),
                InteractiveMeasurementInput(
                  label: 'Waist',
                  unit: 'cm',
                  icon: Icons.accessibility_new_rounded,
                  lastValue: latest?.waist,
                  min: 40,
                  max: 150,
                  onChanged: (val) => waist = val,
                ),
                InteractiveMeasurementInput(
                  label: 'Hips',
                  unit: 'cm',
                  icon: Icons.accessibility_rounded,
                  lastValue: latest?.hips,
                  min: 50,
                  max: 200,
                  onChanged: (val) => hips = val,
                ),
                InteractiveMeasurementInput(
                  label: 'Arms',
                  unit: 'cm',
                  icon: Icons.fitness_center_rounded,
                  lastValue: latest?.arms,
                  min: 20,
                  max: 60,
                  onChanged: (val) => arms = val,
                ),
                InteractiveMeasurementInput(
                  label: 'Thighs',
                  unit: 'cm',
                  icon: Icons.directions_run_rounded,
                  lastValue: latest?.thighs,
                  min: 30,
                  max: 100,
                  onChanged: (val) => thighs = val,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: isDark ? AppTheme.textSecondary : AppTheme.lightTextSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final user = FirebaseAuth.instance.currentUser;
              if (user == null) return;

              final measurement = BodyMeasurements(
                id: '',
                userId: user.uid,
                date: DateTime.now(),
                weight: weight,
                chest: chest,
                waist: waist,
                hips: hips,
                arms: arms,
                thighs: thighs,
              );

              await Provider.of<UserProfileProvider>(context, listen: false)
                  .addMeasurement(measurement);
              
              if (context.mounted) Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.deepPurple,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteMeasurement(String id) async {
    await Provider.of<UserProfileProvider>(context, listen: false).deleteMeasurement(id);
  }
}
