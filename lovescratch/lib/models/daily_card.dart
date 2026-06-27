import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents one day's scratch card instance for a specific couple.
/// Firestore path: couples/{coupleId}/daily_cards/{yyyy-MM-dd}
///
/// Using the date string as the document ID makes "today's card" a direct
/// lookup instead of a query, and naturally prevents duplicate cards per day.
class DailyCard {
  final String dateId; // 'yyyy-MM-dd'
  final String activityId;
  final bool partnerAScratched;
  final bool partnerBScratched;
  final DateTime? partnerAScratchedAt;
  final DateTime? partnerBScratchedAt;
  final DateTime createdAt;

  DailyCard({
    required this.dateId,
    required this.activityId,
    this.partnerAScratched = false,
    this.partnerBScratched = false,
    this.partnerAScratchedAt,
    this.partnerBScratchedAt,
    required this.createdAt,
  });

  bool get isFullyCompleted => partnerAScratched && partnerBScratched;
  bool get isPartiallyCompleted => partnerAScratched || partnerBScratched;

  factory DailyCard.fromMap(String id, Map<String, dynamic> map) {
    return DailyCard(
      dateId: id,
      activityId: map['activityId'] ?? '',
      partnerAScratched: map['partnerAScratched'] ?? false,
      partnerBScratched: map['partnerBScratched'] ?? false,
      partnerAScratchedAt:
          (map['partnerAScratchedAt'] as Timestamp?)?.toDate(),
      partnerBScratchedAt:
          (map['partnerBScratchedAt'] as Timestamp?)?.toDate(),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'activityId': activityId,
      'partnerAScratched': partnerAScratched,
      'partnerBScratched': partnerBScratched,
      'partnerAScratchedAt': partnerAScratchedAt != null
          ? Timestamp.fromDate(partnerAScratchedAt!)
          : null,
      'partnerBScratchedAt': partnerBScratchedAt != null
          ? Timestamp.fromDate(partnerBScratchedAt!)
          : null,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
