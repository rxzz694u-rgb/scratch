/// Represents a reusable activity/challenge template.
/// Firestore path: activities/{activityId}
/// This is the master catalog the admin dashboard manages —
/// daily cards reference an activityId rather than duplicating content.
enum ActivityCategory { romance, affection, dateNight, surprise }

enum ActivityDifficulty { easy, medium, bold }

class Activity {
  final String activityId;
  final String title;
  final String description;
  final ActivityCategory category;
  final ActivityDifficulty difficulty;
  final int estimatedMinutes;
  final int rewardPoints;
  final String? illustrationUrl;
  final String? seasonalTag; // e.g. 'valentines', 'anniversary'
  final bool isActive;

  Activity({
    required this.activityId,
    required this.title,
    required this.description,
    required this.category,
    this.difficulty = ActivityDifficulty.easy,
    this.estimatedMinutes = 10,
    this.rewardPoints = 10,
    this.illustrationUrl,
    this.seasonalTag,
    this.isActive = true,
  });

  factory Activity.fromMap(String id, Map<String, dynamic> map) {
    return Activity(
      activityId: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      category: ActivityCategory.values.firstWhere(
        (c) => c.name == map['category'],
        orElse: () => ActivityCategory.romance,
      ),
      difficulty: ActivityDifficulty.values.firstWhere(
        (d) => d.name == map['difficulty'],
        orElse: () => ActivityDifficulty.easy,
      ),
      estimatedMinutes: map['estimatedMinutes'] ?? 10,
      rewardPoints: map['rewardPoints'] ?? 10,
      illustrationUrl: map['illustrationUrl'],
      seasonalTag: map['seasonalTag'],
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category.name,
      'difficulty': difficulty.name,
      'estimatedMinutes': estimatedMinutes,
      'rewardPoints': rewardPoints,
      'illustrationUrl': illustrationUrl,
      'seasonalTag': seasonalTag,
      'isActive': isActive,
    };
  }
}
