import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../models/daily_card.dart';
import '../models/couple.dart';

class DailyCardService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _dateFormat = DateFormat('yyyy-MM-dd');

  String get _todayId => _dateFormat.format(DateTime.now());

  CollectionReference<Map<String, dynamic>> _cardsRef(String coupleId) =>
      _db.collection('couples').doc(coupleId).collection('daily_cards');

  /// Fetches today's card for a couple, creating it (with a randomly
  /// assigned active activity) if it doesn't exist yet.
  Future<DailyCard> getOrCreateTodayCard(String coupleId) async {
    final ref = _cardsRef(coupleId).doc(_todayId);
    final existing = await ref.get();
    if (existing.exists) {
      return DailyCard.fromMap(_todayId, existing.data()!);
    }

    final activityId = await _pickRandomActiveActivityId();
    final card = DailyCard(
      dateId: _todayId,
      activityId: activityId,
      createdAt: DateTime.now(),
    );

    // setData with merge guards against a race if both partners' clients
    // try to create today's card at the same moment.
    await ref.set(card.toMap(), SetOptions(merge: true));
    final fresh = await ref.get();
    return DailyCard.fromMap(_todayId, fresh.data()!);
  }

  Stream<DailyCard?> watchTodayCard(String coupleId) {
    return _cardsRef(coupleId).doc(_todayId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return DailyCard.fromMap(_todayId, doc.data()!);
    });
  }

  Future<String> _pickRandomActiveActivityId() async {
    final snap = await _db
        .collection('activities')
        .where('isActive', isEqualTo: true)
        .get();

    if (snap.docs.isEmpty) {
      throw Exception(
        'No active activities found. Seed the activities collection first.',
      );
    }
    final rand = Random();
    return snap.docs[rand.nextInt(snap.docs.length)].id;
  }

  /// Marks the card scratched for whichever partner this uid belongs to,
  /// then — if both partners are now done — advances the couple's streak.
  Future<void> markScratched({
    required String coupleId,
    required String uid,
  }) async {
    final coupleRef = _db.collection('couples').doc(coupleId);
    final cardRef = _cardsRef(coupleId).doc(_todayId);

    await _db.runTransaction((txn) async {
      final coupleSnap = await txn.get(coupleRef);
      final cardSnap = await txn.get(cardRef);

      if (!coupleSnap.exists || !cardSnap.exists) {
        throw Exception('Couple or today\'s card not found.');
      }

      final couple = Couple.fromMap(coupleRef.id, coupleSnap.data()!);
      final isPartnerA = couple.partnerAUid == uid;
      final isPartnerB = couple.partnerBUid == uid;
      if (!isPartnerA && !isPartnerB) {
        throw Exception('This user is not part of this couple.');
      }

      final cardUpdate = <String, dynamic>{};
      if (isPartnerA) {
        cardUpdate['partnerAScratched'] = true;
        cardUpdate['partnerAScratchedAt'] = Timestamp.now();
      } else {
        cardUpdate['partnerBScratched'] = true;
        cardUpdate['partnerBScratchedAt'] = Timestamp.now();
      }
      txn.update(cardRef, cardUpdate);

      final existingData = cardSnap.data()!;
      final otherAlreadyDone = isPartnerA
          ? (existingData['partnerBScratched'] ?? false) as bool
          : (existingData['partnerAScratched'] ?? false) as bool;

      // Only advance the streak the moment BOTH partners have completed it.
      if (otherAlreadyDone) {
        final newStreak = couple.currentStreak + 1;
        final newLongest = max(newStreak, couple.longestStreak);
        txn.update(coupleRef, {
          'currentStreak': newStreak,
          'longestStreak': newLongest,
          'lastCompletedDate': Timestamp.fromDate(DateTime.now()),
        });
      }
    });
  }
}
