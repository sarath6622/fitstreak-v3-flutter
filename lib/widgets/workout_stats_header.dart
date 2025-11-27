import 'package:flutter/material.dart';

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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF2D3748),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStat(
            icon: Icons.timer,
            label: 'Time',
            value: _formatTime(elapsedSeconds),
            color: Colors.white70,
          ),
          _buildDivider(),
          _buildStat(
            icon: Icons.local_fire_department,
            label: 'Sets',
            value: '$completedSets/$totalSets',
            color: const Color(0xFFFF6B35),
          ),
          _buildDivider(),
          _buildStat(
            icon: Icons.fitness_center,
            label: 'Volume',
            value: '${totalVolume.toStringAsFixed(0)}kg',
            color: const Color(0xFF7C3AED),
          ),
          if (calories != null && calories! > 0) ...[
            _buildDivider(),
            _buildStat(
              icon: Icons.whatshot,
              label: 'Calories',
              value: '${calories!.toStringAsFixed(0)}',
              color: const Color(0xFFFF9800),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStat({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 24, color: color),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white54,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 60,
      color: Colors.white.withOpacity(0.1),
    );
  }
}
