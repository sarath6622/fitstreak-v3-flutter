import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/tracking_models.dart';
import '../models/exercise_analytics.dart';
import 'dart:math' as math;

class ExerciseProgressScreen extends StatefulWidget {
  final String exerciseName;
  final List<WorkoutHistory> history;
  final ScrollController? scrollController;

  const ExerciseProgressScreen({
    super.key,
    required this.exerciseName,
    required this.history,
    this.scrollController,
  });

  @override
  State<ExerciseProgressScreen> createState() => _ExerciseProgressScreenState();
}

class _ExerciseProgressScreenState extends State<ExerciseProgressScreen> {
  String _selectedTimeRange = '6M';

  @override
  Widget build(BuildContext context) {
    final analytics = ExerciseAnalytics(
      history: widget.history,
      exerciseName: widget.exerciseName,
    );

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          _buildHandle(),
          _buildHeader(context),
          Expanded(
            child: widget.history.isEmpty
                ? _buildEmptyState()
                : ListView(
                    controller: widget.scrollController,
                    padding: const EdgeInsets.only(bottom: 40),
                    children: [
                      _buildHeroSummary(analytics),
                      const SizedBox(height: 20),
                      _buildChart(analytics),
                      const SizedBox(height: 20),
                      _buildMetricsGrid(analytics),
                      const SizedBox(height: 20),
                      _buildInsights(analytics),
                      const SizedBox(height: 20),
                      _buildRecommendations(analytics),
                      const SizedBox(height: 20),
                      _buildRecentHistory(),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHandle() {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Progress Analytics',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                Text(
                  widget.exerciseName,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.close, color: Colors.white, size: 20),
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.insights, size: 64, color: Colors.white.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Text(
            'No data yet',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'Complete workouts to see your progress',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSummary(ExerciseAnalytics analytics) {
    final pr = analytics.allTimePR;
    final current = analytics.currentWorkout;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF3B82F6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withValues(alpha: 0.4),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.emoji_events, color: Colors.amber, size: 24),
              const SizedBox(width: 8),
              Text(
                'PERFORMANCE SUMMARY',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: Colors.white.withValues(alpha: 0.8),
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (current != null) ...[
            Builder(
              builder: (context) {
                // Find the best set (max weight)
                final bestSet = current.sets.reduce((curr, next) => curr.weight > next.weight ? curr : next);
                return RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                    children: [
                      const TextSpan(text: 'Current: '),
                      TextSpan(
                        text: '${bestSet.weight}kg × ${bestSet.reps} reps',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                      ),
                    ],
                  ),
                );
              }
            ),
            const SizedBox(height: 8),
          ],
          RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 16, color: Colors.white),
              children: [
                const TextSpan(text: 'All-Time PR: '),
                TextSpan(
                  text: '${pr.weight}kg × ${pr.reps}',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amber),
                ),
                TextSpan(
                  text: ' (${DateFormat('MMM d, y').format(pr.date)})',
                  style: TextStyle(fontSize: 14, color: Colors.white.withValues(alpha: 0.7)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.trending_up, color: Colors.orange, size: 16),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    analytics.statusMessage,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChart(ExerciseAnalytics analytics) {
    // 1. Flip direction: Reverse history so oldest is at index 0 (Left)
    final filteredHistory = _getFilteredHistory().reversed.toList();
    
    // Calculate min and max for Y-axis scaling
    double minY = 0;
    double maxY = 100;
    
    if (filteredHistory.isNotEmpty) {
      final allWeights = filteredHistory.expand((w) => w.sets.map((s) => s.weight)).toList();
      if (allWeights.isNotEmpty) {
        final minWeight = allWeights.reduce(math.min);
        final maxWeight = allWeights.reduce(math.max);
        
        // Add 10% padding or at least 5kg
        final padding = math.max((maxWeight - minWeight) * 0.1, 5.0);
        
        minY = (minWeight - padding).clamp(0.0, double.infinity);
        maxY = maxWeight + padding;
      }
    }

    // Calculate X-axis interval to prevent overlap
    // Show at most 5 labels
    double xInterval = 1;
    if (filteredHistory.length > 5) {
      xInterval = filteredHistory.length / 4; 
    }
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Flexible(
                child: Text(
                  'Weight & Reps Trend',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTimeRangeChip('3M'),
                  _buildTimeRangeChip('6M'),
                  _buildTimeRangeChip('1Y'),
                  _buildTimeRangeChip('ALL'),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: filteredHistory.isEmpty
                ? Center(
                    child: Text(
                      'No data for this period',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.5)),
                    ),
                  )
                : LineChart(
                    LineChartData(
                      minY: minY,
                      maxY: maxY,
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 10,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Colors.white.withValues(alpha: 0.1),
                            strokeWidth: 1,
                          );
                        },
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            interval: (maxY - minY) / 4, // Dynamic interval
                            getTitlesWidget: (value, meta) {
                              if (value == minY || value == maxY) return const SizedBox(); // Hide edge labels
                              return Text(
                                '${value.toInt()}kg',
                                style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10),
                              );
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: xInterval,
                            getTitlesWidget: (value, meta) {
                              if (value.toInt() >= 0 && value.toInt() < filteredHistory.length) {
                                final date = filteredHistory[value.toInt()].date;
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    DateFormat('MMM d').format(date),
                                    style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 10),
                                  ),
                                );
                              }
                              return const SizedBox();
                            },
                          ),
                        ),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: filteredHistory.asMap().entries.map((entry) {
                            final maxWeight = entry.value.sets.map((s) => s.weight).reduce(math.max);
                            return FlSpot(entry.key.toDouble(), maxWeight);
                          }).toList(),
                          isCurved: true,
                          color: const Color(0xFF7C3AED),
                          barWidth: 3,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                radius: 4,
                                color: const Color(0xFF7C3AED),
                                strokeWidth: 2,
                                strokeColor: const Color(0xFF0F172A),
                              );
                            },
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            gradient: LinearGradient(
                              colors: [
                                const Color(0xFF7C3AED).withValues(alpha: 0.3),
                                const Color(0xFF7C3AED).withValues(alpha: 0.0),
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                      lineTouchData: LineTouchData(
                        touchTooltipData: LineTouchTooltipData(
                          getTooltipColor: (touchedSpot) => const Color(0xFF1E293B),
                          getTooltipItems: (touchedSpots) {
                            return touchedSpots.map((spot) {
                              final workout = filteredHistory[spot.x.toInt()];
                              // Find best set for this workout
                              final bestSet = workout.sets.reduce((curr, next) => curr.weight > next.weight ? curr : next);
                              
                              return LineTooltipItem(
                                '${bestSet.weight}kg × ${bestSet.reps} reps\n${DateFormat('MMM d').format(workout.date)}',
                                const TextStyle(color: Colors.white, fontSize: 12),
                              );
                            }).toList();
                          },
                        ),
                      ),
                    ),
                  ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegendItem(const Color(0xFF7C3AED), 'Max Weight'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeRangeChip(String range) {
    final isSelected = _selectedTimeRange == range;
    return GestureDetector(
      onTap: () => setState(() => _selectedTimeRange = range),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        margin: const EdgeInsets.only(left: 4),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF7C3AED) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? const Color(0xFF7C3AED) : Colors.white.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          range,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: isSelected ? Colors.white : Colors.white.withValues(alpha: 0.6),
          ),
        ),
      ),
    );
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.7))),
      ],
    );
  }

  Widget _buildMetricsGrid(ExerciseAnalytics analytics) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 0.9,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        children: [
          _buildMetricCard(
            icon: Icons.emoji_events,
            iconColor: Colors.amber,
            value: '${analytics.allTimePR.weight}kg',
            label: 'All-Time PR',
            subtitle: DateFormat('MMM d').format(analytics.allTimePR.date),
          ),
          _buildMetricCard(
            icon: Icons.trending_up,
            iconColor: analytics.growthPercentage >= 0 ? Colors.green : Colors.red,
            value: '${analytics.growthPercentage >= 0 ? '+' : ''}${analytics.growthPercentage.toStringAsFixed(0)}%',
            label: '6mo Growth',
            subtitle: 'Weight',
          ),
          _buildMetricCard(
            icon: Icons.local_fire_department,
            iconColor: Colors.orange,
            value: '${analytics.workoutsThisMonth}x',
            label: 'Performed',
            subtitle: 'This Month',
          ),
          _buildMetricCard(
            icon: Icons.fitness_center,
            iconColor: const Color(0xFF8B5CF6),
            value: '${analytics.estimated1RM.toStringAsFixed(0)}kg',
            label: 'Est. 1RM',
            subtitle: 'Tap for info',
            onTap: () => _show1RMExplanation(),
          ),
          _buildMetricCard(
            icon: Icons.bar_chart,
            iconColor: Colors.cyan,
            value: '${(analytics.totalVolume / 1000).toStringAsFixed(1)}k kg',
            label: 'Total Volume',
            subtitle: '6 months',
          ),
          _buildMetricCard(
            icon: Icons.check_circle,
            iconColor: Colors.green,
            value: '${analytics.successRate.toStringAsFixed(0)}%',
            label: 'Success Rate',
            subtitle: 'Completed',
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required Color iconColor,
    required String value,
    required String label,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B).withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF334155)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: iconColor, size: 16),
            ),
            const Spacer(),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey[400]),
            ),
            Text(
              subtitle,
              style: TextStyle(fontSize: 9, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsights(ExerciseAnalytics analytics) {
    final insights = analytics.insights;
    if (insights.isEmpty) return const SizedBox();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF3B82F6).withValues(alpha: 0.1),
            const Color(0xFF8B5CF6).withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF3B82F6).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.lightbulb, color: Color(0xFF3B82F6), size: 20),
              SizedBox(width: 8),
              Text(
                'INSIGHTS',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 0.5, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...insights.map((insight) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontSize: 14, color: Color(0xFF3B82F6))),
                    Expanded(
                      child: Text(
                        insight,
                        style: TextStyle(fontSize: 13, color: Colors.grey[300]),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildRecommendations(ExerciseAnalytics analytics) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF10B981).withValues(alpha: 0.1),
            const Color(0xFF059669).withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.flag, color: Color(0xFF10B981), size: 20),
              SizedBox(width: 8),
              Text(
                'RECOMMENDATIONS',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 0.5, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            analytics.recommendation,
            style: const TextStyle(fontSize: 14, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentHistory() {
    final recentHistory = widget.history.take(10).toList();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Recent History',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),
          ...recentHistory.map((workout) => _buildHistoryItem(workout)),
          if (widget.history.length > 10)
            TextButton(
              onPressed: () {
                // Show full history
              },
              child: Text('View All ${widget.history.length} Sessions →'),
            ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(WorkoutHistory workout) {
    final bestSet = workout.sets.reduce((curr, next) => curr.weight > next.weight ? curr : next);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                DateFormat('MMM').format(workout.date).toUpperCase(),
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey[500]),
              ),
              Text(
                DateFormat('dd').format(workout.date),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Best: ${bestSet.weight}kg × ${bestSet.reps}',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                ),
                Text(
                  '${workout.sets.length} sets • Vol: ${workout.totalVolume.toStringAsFixed(0)}kg',
                  style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                ),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: Colors.grey[600], size: 20),
        ],
      ),
    );
  }

  void _show1RMExplanation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: const Text('What is 1RM?', style: TextStyle(color: Colors.white)),
        content: const Text(
          'One-Rep Max (1RM) is the maximum weight you can lift for a single repetition.\n\n'
          'We estimate it using the Epley formula:\n'
          '1RM = weight × (1 + reps/30)\n\n'
          'This helps predict your maximum strength without testing it directly.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  List<WorkoutHistory> _getFilteredHistory() {
    final now = DateTime.now();
    DateTime cutoffDate;

    switch (_selectedTimeRange) {
      case '3M':
        cutoffDate = now.subtract(const Duration(days: 90));
        break;
      case '6M':
        cutoffDate = now.subtract(const Duration(days: 180));
        break;
      case '1Y':
        cutoffDate = now.subtract(const Duration(days: 365));
        break;
      case 'ALL':
        return widget.history;
      default:
        cutoffDate = now.subtract(const Duration(days: 180));
    }

    return widget.history.where((w) => w.date.isAfter(cutoffDate)).toList();
  }
}
