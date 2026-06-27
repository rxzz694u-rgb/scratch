import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a linked couple.
/// Firestore path: couples/{coupleId}
class Couple {
  final String coupleId;
  final String inviteCode; // short shareable code, unique
  final String partnerAUid;
  final String? partnerBUid; // null until partner joins
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastCompletedDate; // last calendar day both scratched
  final DateTime anniversaryDate;
  final String theme; // e.g. 'romantic_pink'
  final DateTime createdAt;

  Couple({
    required this.coupleId,
    required this.inviteCode,
    required this.partnerAUid,
    this.partnerBUid,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastCompletedDate,
    required this.anniversaryDate,
    this.theme = 'romantic_pink',
    required this.createdAt,
  });

  bool get isComplete => partnerBUid != null;

  int get daysTogether =>
      DateTime.now().difference(anniversaryDate).inDays.clamp(0, 999999);

  factory Couple.fromMap(String id, Map<String, dynamic> map) {
    return Couple(
      coupleId: id,
      inviteCode: map['inviteCode'] ?? '',
      partnerAUid: map['partnerAUid'] ?? '',
      partnerBUid: map['partnerBUid'],
      currentStreak: map['currentStreak'] ?? 0,
      longestStreak: map['longestStreak'] ?? 0,
      lastCompletedDate: (map['lastCompletedDate'] as Timestamp?)?.toDate(),
      anniversaryDate:
          (map['anniversaryDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      theme: map['theme'] ?? 'romantic_pink',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'inviteCode': inviteCode,
      'partnerAUid': partnerAUid,
      'partnerBUid': partnerBUid,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'lastCompletedDate': lastCompletedDate != null
          ? Timestamp.fromDate(lastCompletedDate!)
          : null,
      'anniversaryDate': Timestamp.fromDate(anniversaryDate),
      'theme': theme,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
