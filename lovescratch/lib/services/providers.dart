import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/app_user.dart';
import '../models/couple.dart';
import '../models/daily_card.dart';
import '../models/activity.dart';
import 'auth_service.dart';
import 'couple_service.dart';
import 'daily_card_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final authServiceProvider = Provider((ref) => AuthService());
final coupleServiceProvider = Provider((ref) => CoupleService());
final dailyCardServiceProvider = Provider((ref) => DailyCardService());

/// Raw Firebase auth state (null when signed out).
final firebaseUserProvider = StreamProvider<User?>((ref) {
  return ref.watch(authServiceProvider).authStateChanges;
});

/// The current user's Firestore profile, kept live.
final currentAppUserProvider = StreamProvider<AppUser?>((ref) {
  final fbUser = ref.watch(firebaseUserProvider).value;
  if (fbUser == null) return Stream.value(null);
  return ref.watch(authServiceProvider).watchUser(fbUser.uid);
});

/// The couple doc for the current user, if linked. Null while unlinked.
final currentCoupleProvider = StreamProvider<Couple?>((ref) {
  final appUser = ref.watch(currentAppUserProvider).value;
  if (appUser?.coupleId == null) return Stream.value(null);
  return ref.watch(coupleServiceProvider).watchCouple(appUser!.coupleId!);
});

/// Today's daily card for the linked couple, created on first access.
final todayCardProvider = StreamProvider<DailyCard?>((ref) {
  final couple = ref.watch(currentCoupleProvider).value;
  if (couple == null) return Stream.value(null);

  // Fire-and-forget the get-or-create; the stream below will pick up
  // the doc once it exists.
  ref.read(dailyCardServiceProvider).getOrCreateTodayCard(couple.coupleId);
  return ref.watch(dailyCardServiceProvider).watchTodayCard(couple.coupleId);
});

/// Resolves the Activity referenced by today's card.
final todayActivityProvider = FutureProvider<Activity?>((ref) async {
  final card = ref.watch(todayCardProvider).value;
  if (card == null) return null;
  final doc = await FirebaseFirestore.instance
      .collection('activities')
      .doc(card.activityId)
      .get();
  if (!doc.exists) return null;
  return Activity.fromMap(doc.id, doc.data()!);
});
