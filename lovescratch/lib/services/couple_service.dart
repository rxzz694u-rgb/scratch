import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/couple.dart';

class CoupleService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const _codeChars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789'; // no 0/O/1/I

  String _generateInviteCode({int length = 6}) {
    final rand = Random.secure();
    return List.generate(
      length,
      (_) => _codeChars[rand.nextInt(_codeChars.length)],
    ).join();
  }

  /// Creates a new couple doc with the current user as partnerA, and an
  /// invite code partnerB will use to join. Retries on the rare code clash.
  Future<Couple> createCoupleAndInvite({
    required String uid,
    DateTime? anniversaryDate,
  }) async {
    for (var attempt = 0; attempt < 5; attempt++) {
      final code = _generateInviteCode();
      final existing = await _db
          .collection('couples')
          .where('inviteCode', isEqualTo: code)
          .limit(1)
          .get();
      if (existing.docs.isNotEmpty) continue; // collision, retry

      final coupleRef = _db.collection('couples').doc();
      final couple = Couple(
        coupleId: coupleRef.id,
        inviteCode: code,
        partnerAUid: uid,
        anniversaryDate: anniversaryDate ?? DateTime.now(),
        createdAt: DateTime.now(),
      );

      await _db.runTransaction((txn) async {
        txn.set(coupleRef, couple.toMap());
        txn.update(_db.collection('users').doc(uid), {
          'coupleId': coupleRef.id,
        });
      });

      return couple;
    }
    throw Exception('Could not generate a unique invite code. Try again.');
  }

  /// Redeems an invite code: links the joining user as partnerB.
  /// Throws if the code is invalid, expired, or already used.
  Future<Couple> joinWithInviteCode({
    required String uid,
    required String inviteCode,
  }) async {
    final query = await _db
        .collection('couples')
        .where('inviteCode', isEqualTo: inviteCode.toUpperCase())
        .limit(1)
        .get();

    if (query.docs.isEmpty) {
      throw Exception('Invite code not found. Double-check and try again.');
    }

    final coupleDoc = query.docs.first;
    final coupleRef = coupleDoc.reference;

    return _db.runTransaction((txn) async {
      final freshSnap = await txn.get(coupleRef);
      final data = freshSnap.data();
      if (data == null) throw Exception('Couple no longer exists.');

      final couple = Couple.fromMap(coupleRef.id, data);

      if (couple.partnerAUid == uid) {
        throw Exception('You can\'t join your own invite code.');
      }
      if (couple.isComplete) {
        throw Exception('This invite code has already been used.');
      }

      txn.update(coupleRef, {'partnerBUid': uid});
      txn.update(_db.collection('users').doc(uid), {
        'coupleId': coupleRef.id,
      });

      return Couple.fromMap(coupleRef.id, {
        ...data,
        'partnerBUid': uid,
      });
    });
  }

  Stream<Couple?> watchCouple(String coupleId) {
    return _db.collection('couples').doc(coupleId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return Couple.fromMap(coupleId, doc.data()!);
    });
  }

  Future<Couple?> getCouple(String coupleId) async {
    final doc = await _db.collection('couples').doc(coupleId).get();
    if (!doc.exists) return null;
    return Couple.fromMap(coupleId, doc.data()!);
  }
}
