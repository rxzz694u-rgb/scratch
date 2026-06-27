import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a single user/partner account.
/// Firestore path: users/{uid}
class AppUser {
  final String uid;
  final String displayName;
  final String email;
  final String? photoUrl;
  final String? coupleId; // null until linked with a partner
  final String? fcmToken;
  final int lovePoints;
  final DateTime createdAt;

  AppUser({
    required this.uid,
    required this.displayName,
    required this.email,
    this.photoUrl,
    this.coupleId,
    this.fcmToken,
    this.lovePoints = 0,
    required this.createdAt,
  });

  bool get isLinked => coupleId != null;

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      displayName: map['displayName'] ?? '',
      email: map['email'] ?? '',
      photoUrl: map['photoUrl'],
      coupleId: map['coupleId'],
      fcmToken: map['fcmToken'],
      lovePoints: map['lovePoints'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'photoUrl': photoUrl,
      'coupleId': coupleId,
      'fcmToken': fcmToken,
      'lovePoints': lovePoints,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  AppUser copyWith({
    String? displayName,
    String? photoUrl,
    String? coupleId,
    String? fcmToken,
    int? lovePoints,
  }) {
    return AppUser(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email,
      photoUrl: photoUrl ?? this.photoUrl,
      coupleId: coupleId ?? this.coupleId,
      fcmToken: fcmToken ?? this.fcmToken,
      lovePoints: lovePoints ?? this.lovePoints,
      createdAt: createdAt,
    );
  }
}
