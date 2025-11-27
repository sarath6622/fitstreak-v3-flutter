class LeaderboardEntry {
  final String id;
  final String name;
  final int score; // Could be workout count or streak days
  final int rank;
  final String? profileImage;
  final bool isCurrentUser;

  LeaderboardEntry({
    required this.id,
    required this.name,
    required this.score,
    required this.rank,
    this.profileImage,
    this.isCurrentUser = false,
  });
}
