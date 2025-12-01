import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/tracking_models.dart';
import 'dart:math' as math;

class ExerciseHistoryGraph extends StatelessWidget {
  final String exerciseName;
  final List<WorkoutHistory> history;

  const ExerciseHistoryGraph({
    super.key,
    required this.exerciseName,
    required this.history,
  });

  @override
  Widget build(BuildContext context) {
    // Sort history by date ascending for the graph
    final sortedHistory = List<WorkoutHistory>.from(history)
      ..sort((a, b) => a.date.compareTo(b.date));

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A), // Deep Navy
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
      ),
      child: Column(
        children: [
          // Handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '6 Month Progress',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exerciseName,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.white.withValues(alpha: 0.6),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 20, color: Colors.white),
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          Expanded(
            child: sortedHistory.isEmpty
                ? _buildEmptyState()
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Main Trend Graph
                        _buildTrendGraph(sortedHistory),
                        const SizedBox(height: 24),

                        // Stats Grid
                        _buildStatsGrid(sortedHistory),
                        const SizedBox(height: 32),

                        // History List
                        const Text(
                          'Recent Sessions',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildHistoryList(history), // Pass original (descending) history
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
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
          Icon(Icons.history, size: 64, color: Colors.white.withValues(alpha: 0.2)),
          const SizedBox(height: 16),
          Text(
            'No history found',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendGraph(List<WorkoutHistory> data) {
    // Calculate max weight per session for the graph
    final points = data.map((h) {
      final maxWeight = h.sets.map((s) => s.weight).reduce(math.max);
      return maxWeight;
    }).toList();

    return Container(
      height: 240,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Max Weight Trend',
                style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w600),
              ),
              Icon(Icons.show_chart, color: Color(0xFF8B5CF6), size: 16),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: CustomPaint(
              painter: TrendGraphPainter(
                values: points,
                dates: data.map((h) => h.date).toList(),
              ),
              size: Size.infinite,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(List<WorkoutHistory> data) {
    // Calculate stats
    double bestWeight = 0;
    double totalVolume = 0;
    int totalSets = 0;

    for (var h in data) {
      for (var s in h.sets) {
        if (s.weight > bestWeight) bestWeight = s.weight;
        totalSets++;
      }
      totalVolume += h.totalVolume;
    }

    // Estimated 1RM (using Epley formula on best set)
    double best1RM = 0;
    for (var h in data) {
      for (var s in h.sets) {
        if (s.reps > 0) {
          final e1rm = s.weight * (1 + s.reps / 30);
          if (e1rm > best1RM) best1RM = e1rm;
        }
      }
    }

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 1.5,
      children: [
        _buildStatCard('Personal Best', '${bestWeight}kg', Icons.emoji_events, const Color(0xFFF59E0B)),
        _buildStatCard('Est. 1RM', '${best1RM.toStringAsFixed(1)}kg', Icons.fitness_center, const Color(0xFF8B5CF6)),
        _buildStatCard('Total Volume', '${(totalVolume / 1000).toStringAsFixed(1)}k kg', Icons.layers, const Color(0xFF10B981)),
        _buildStatCard('Total Sets', '$totalSets', Icons.repeat, const Color(0xFF3B82F6)),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B).withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryList(List<WorkoutHistory> history) {
    // History is already sorted descending by default in the list passed to this widget?
    // The parent passed 'history' which we assume is descending (recent first).
    // 'sortedHistory' was ascending for the graph.
    
    return Column(
      children: history.map((workout) {
        final bestSet = workout.sets.reduce((curr, next) => curr.weight > next.weight ? curr : next);
        
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Row(
            children: [
              // Date Box
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      DateFormat('MMM').format(workout.date).toUpperCase(),
                      style: const TextStyle(color: Colors.white54, fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      DateFormat('dd').format(workout.date),
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              
              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Best: ${bestSet.weight}kg × ${bestSet.reps}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${workout.sets.length} sets • Vol: ${workout.totalVolume.toStringAsFixed(0)}kg',
                      style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 12),
                    ),
                  ],
                ),
              ),
              
              // Arrow
              Icon(Icons.chevron_right, color: Colors.white.withValues(alpha: 0.2)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class TrendGraphPainter extends CustomPainter {
  final List<double> values;
  final List<DateTime> dates;

  TrendGraphPainter({required this.values, required this.dates});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.isEmpty) return;

    final paint = Paint()
      ..color = const Color(0xFF8B5CF6)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF8B5CF6).withValues(alpha: 0.3),
          const Color(0xFF8B5CF6).withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final maxVal = values.reduce(math.max);
    final minVal = values.reduce(math.min);
    final range = (maxVal - minVal) == 0 ? 10.0 : (maxVal - minVal);
    
    // Padding
    const topPad = 20.0;
    const bottomPad = 20.0;
    final graphHeight = size.height - topPad - bottomPad;

    final path = Path();
    final fillPath = Path();

    for (int i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1 == 0 ? 1 : values.length - 1)) * size.width;
      
      // Normalize
      final normalized = (values[i] - minVal) / range;
      final y = size.height - bottomPad - (normalized * graphHeight);

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        // Smooth curve
        final prevX = ((i - 1) / (values.length - 1 == 0 ? 1 : values.length - 1)) * size.width;
        final prevNormalized = (values[i - 1] - minVal) / range;
        final prevY = size.height - bottomPad - (prevNormalized * graphHeight);
        
        final controlX1 = prevX + (x - prevX) / 2;
        final controlX2 = prevX + (x - prevX) / 2;
        
        path.cubicTo(controlX1, prevY, controlX2, y, x, y);
        fillPath.cubicTo(controlX1, prevY, controlX2, y, x, y);
      }

      // Draw Point
      canvas.drawCircle(Offset(x, y), 4, Paint()..color = const Color(0xFF8B5CF6));
      canvas.drawCircle(Offset(x, y), 2, Paint()..color = const Color(0xFF0F172A));
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
