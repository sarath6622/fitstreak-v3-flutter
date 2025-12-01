import 'package:flutter/material.dart';
import 'dart:ui';

class WorkoutStatsHeader extends StatelessWidget {
  final int elapsedSeconds;
  final int completedSets;
  final int totalSets;
  final double totalVolume;
  final double? calories;

  const WorkoutStatsHeader({
    super.key,
    required this.elapsedSeconds,
    required this.completedSets,
    required this.totalSets,
    required this.totalVolume,
    this.calories,
  });

  String _formatTime(int seconds) {
    final hours = seconds ~/ 3600;
    final minutes = (seconds % 3600) ~/ 60;
    final secs = seconds % 60;
    
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.03),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.15),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildStat(
                label: 'TIME',
                value: _formatTime(elapsedSeconds),
                subValue: 'Active',
                align: CrossAxisAlignment.start,
              ),
              _buildDivider(),
              _buildStat(
                label: 'SETS',
                value: '$completedSets/$totalSets',
                subValue: 'Done',
                align: CrossAxisAlignment.center,
              ),
              _buildDivider(),
              _buildStat(
                label: 'VOLUME',
                value: '${(totalVolume / 1000).toStringAsFixed(1)}k',
                subValue: 'Kg',
                align: CrossAxisAlignment.center,
              ),
              _buildDivider(),
              _buildStat(
                label: 'CALORIES',
                value: (calories ?? 0).toStringAsFixed(0),
                subValue: 'Kcal',
                align: CrossAxisAlignment.end,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStat({
    required String label,
    required String value,
    required String subValue,
    required CrossAxisAlignment align,
  }) {
    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: Colors.white.withValues(alpha: 0.5),
            letterSpacing: 1.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: -0.5,
          ),
        ),
        Text(
          subValue,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF7C3AED).withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 40,
      color: Colors.white.withValues(alpha: 0.1),
    );
  }
}
