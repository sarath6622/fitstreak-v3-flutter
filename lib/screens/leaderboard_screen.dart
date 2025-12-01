import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../models/leaderboard_entry.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  // Mock Data
  final List<LeaderboardEntry> _entries = [
    LeaderboardEntry(id: '1', name: 'FitBeast', score: 42, rank: 1, profileImage: null),
    LeaderboardEntry(id: '2', name: 'GymRat99', score: 38, rank: 2, profileImage: null),
    LeaderboardEntry(id: '3', name: 'SarahLifts', score: 35, rank: 3, profileImage: null),
    LeaderboardEntry(id: '4', name: 'IronMike', score: 30, rank: 4, profileImage: null),
    LeaderboardEntry(id: '5', name: 'You', score: 28, rank: 5, profileImage: null, isCurrentUser: true),
    LeaderboardEntry(id: '6', name: 'CardioKing', score: 25, rank: 6, profileImage: null),
    LeaderboardEntry(id: '7', name: 'YogaQueen', score: 22, rank: 7, profileImage: null),
    LeaderboardEntry(id: '8', name: 'NewbieGainz', score: 15, rank: 8, profileImage: null),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final top3 = _entries.take(3).toList();
    final rest = _entries.skip(3).toList();

    return Scaffold(
      backgroundColor: isDark ? Colors.black : const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text('Leaderboard', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Podium Section
          Container(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark 
                    ? [Colors.black, const Color(0xFF1E1E1E)]
                    : [Colors.white, const Color(0xFFF5F7FA)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _buildPodiumItem(top3[1], 2, isDark), // Silver
                _buildPodiumItem(top3[0], 1, isDark), // Gold
                _buildPodiumItem(top3[2], 3, isDark), // Bronze
              ],
            ),
          ),

          // List Section
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF121212) : Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 20,
                    offset: const Offset(0, -5),
                  ),
                ],
              ),
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: rest.length,
                itemBuilder: (context, index) {
                  final entry = rest[index];
                  return _buildListItem(entry, isDark)
                      .animate()
                      .fadeIn(delay: (100 * index).ms)
                      .slideX(begin: 0.1, end: 0);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPodiumItem(LeaderboardEntry entry, int place, bool isDark) {
    final double height = place == 1 ? 160 : (place == 2 ? 130 : 100);
    final Color color = place == 1 
        ? const Color(0xFFFFD700) // Gold
        : (place == 2 ? const Color(0xFFC0C0C0) : const Color(0xFFCD7F32)); // Silver, Bronze

    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Avatar
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
            ),
            child: CircleAvatar(
              radius: place == 1 ? 35 : 25,
              backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
              child: Text(
                entry.name[0],
                style: TextStyle(
                  fontSize: place == 1 ? 24 : 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
            ),
          ).animate().scale(delay: (place * 200).ms),
          const SizedBox(height: 8),
          
          // Name
          Text(
            entry.name,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: isDark ? Colors.white : Colors.black,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),

          // Bar
          Container(
            width: double.infinity,
            height: height,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border.all(color: color.withValues(alpha: 0.5)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${entry.rank}',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                Text(
                  '${entry.score}',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ),
                const Text(
                  'Streak',
                  style: TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
          ).animate().slideY(begin: 1, end: 0, duration: 600.ms, curve: Curves.easeOutBack),
        ],
      ),
    );
  }

  Widget _buildListItem(LeaderboardEntry entry, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: entry.isCurrentUser 
            ? const Color(0xFF7C3AED).withValues(alpha: 0.1) 
            : (isDark ? const Color(0xFF1E1E1E) : Colors.grey[50]),
        borderRadius: BorderRadius.circular(16),
        border: entry.isCurrentUser 
            ? Border.all(color: const Color(0xFF7C3AED).withValues(alpha: 0.5))
            : null,
      ),
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Text(
              '#${entry.rank}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.grey[400] : Colors.grey[600],
              ),
            ),
          ),
          CircleAvatar(
            radius: 20,
            backgroundColor: isDark ? Colors.grey[800] : Colors.grey[200],
            child: Text(
              entry.name[0],
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              entry.name,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${entry.score} 🔥',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFFF9800),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
