import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';

import '../core/utils/date_utils.dart';
import '../core/utils/streak_calculator.dart';
import '../features/habits/models/habit.dart';
import '../features/habits/models/habit_log.dart';
import '../features/profile/models/user_profile.dart';

class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;
  final _uuid = const Uuid();

  String? get userId => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _userRef(String uid) =>
      _db.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _habitsRef(String uid) =>
      _userRef(uid).collection('habits');

  CollectionReference<Map<String, dynamic>> _logsRef(String uid) =>
      _userRef(uid).collection('logs');

  Stream<UserProfile?> watchUserProfile() {
    final uid = userId;
    if (uid == null) return Stream.value(null);
    return _userRef(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserProfile.fromFirestore(doc);
    });
  }

  Stream<List<Habit>> watchHabits() {
    final uid = userId;
    if (uid == null) return Stream.value([]);
    return _habitsRef(uid)
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: false)
        .snapshots()
        .map((snap) => snap.docs.map(Habit.fromFirestore).toList());
  }

  Stream<List<Habit>> watchAllHabits() {
    final uid = userId;
    if (uid == null) return Stream.value([]);
    return _habitsRef(uid).orderBy('createdAt').snapshots().map(
          (snap) => snap.docs.map(Habit.fromFirestore).toList(),
        );
  }

  Stream<HabitLog?> watchLogForDate(String dateKey) {
    final uid = userId;
    if (uid == null) return Stream.value(null);
    return _logsRef(uid).doc(dateKey).snapshots().map((doc) {
      if (!doc.exists) return HabitLog.empty(dateKey);
      return HabitLog.fromFirestore(doc);
    });
  }

  Stream<Map<String, HabitLog>> watchLogsInRange({
    required DateTime start,
    required DateTime end,
  }) {
    final uid = userId;
    if (uid == null) return Stream.value({});
    final startKey = AppDateUtils.toDateKey(start);
    final endKey = AppDateUtils.toDateKey(end);

    return _logsRef(uid)
        .where('date', isGreaterThanOrEqualTo: startKey)
        .where('date', isLessThanOrEqualTo: endKey)
        .snapshots()
        .map((snap) {
      final map = <String, HabitLog>{};
      for (final doc in snap.docs) {
        final log = HabitLog.fromFirestore(doc);
        map[log.date] = log;
      }
      return map;
    });
  }

  Future<String> saveHabit(Habit habit, {bool isNew = false}) async {
    final uid = userId;
    if (uid == null) throw StateError('Not signed in');

    final id = isNew ? _uuid.v4() : habit.id;
    final data = habit.toFirestore();
    if (isNew) {
      data['createdAt'] = FieldValue.serverTimestamp();
    }
    await _habitsRef(uid).doc(id).set(data, SetOptions(merge: !isNew));
    return id;
  }

  Future<void> deleteHabit(String habitId) async {
    final uid = userId;
    if (uid == null) return;
    await _habitsRef(uid).doc(habitId).update({'isActive': false});
  }

  Future<void> setCompletion({
    required String habitId,
    required Habit habit,
    required String dateKey,
    required dynamic value,
  }) async {
    final uid = userId;
    if (uid == null) throw StateError('Not signed in');

    final logRef = _logsRef(uid).doc(dateKey);
    final wasCompleted = await _wasHabitCompleted(uid, dateKey, habit);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(logRef);
      final completions = snap.exists
          ? Map<String, dynamic>.from(
              (snap.data()?['completions'] as Map<String, dynamic>?) ?? {},
            )
          : <String, dynamic>{};

      if (value == null) {
        completions.remove(habitId);
      } else {
        completions[habitId] = value;
      }

      tx.set(
        logRef,
        {
          'date': dateKey,
          'completions': completions,
        },
        SetOptions(merge: true),
      );
    });

    final isNowCompleted = _completionValue(habit, value);
    if (!wasCompleted && isNowCompleted) {
      await _userRef(uid).update({
        'totalCompleted': FieldValue.increment(1),
      });
    } else if (wasCompleted && !isNowCompleted) {
      await _userRef(uid).update({
        'totalCompleted': FieldValue.increment(-1),
      });
    }

    await _refreshHabitStreak(uid, habit);
    await _refreshUserLongestStreak(uid);
  }

  bool _completionValue(Habit habit, dynamic value) {
    if (value == null) return false;
    if (habit.type == HabitType.yesNo) return value == true;
    if (value is num) return value >= habit.targetValue;
    return false;
  }

  Future<bool> _wasHabitCompleted(
    String uid,
    String dateKey,
    Habit habit,
  ) async {
    final snap = await _logsRef(uid).doc(dateKey).get();
    if (!snap.exists) return false;
    final log = HabitLog.fromFirestore(snap);
    return log.isCompleted(habit);
  }

  Future<void> _refreshHabitStreak(String uid, Habit habit) async {
    final logs = await _fetchLogsForStreak(uid, days: 120);
    final streak = StreakCalculator.habitStreak(habit: habit, logsByDate: logs);
    final best = streak > habit.bestStreak ? streak : habit.bestStreak;
    await _habitsRef(uid).doc(habit.id).update({
      'currentStreak': streak,
      'bestStreak': best,
    });
  }

  Future<void> _refreshUserLongestStreak(String uid) async {
    final habitsSnap = await _habitsRef(uid).where('isActive', isEqualTo: true).get();
    final habits = habitsSnap.docs.map(Habit.fromFirestore).toList();
    final logs = await _fetchLogsForStreak(uid, days: 365);
    final streak = StreakCalculator.overallStreak(
      habits: habits,
      logsByDate: logs,
    );
    final userSnap = await _userRef(uid).get();
    final currentBest =
        (userSnap.data()?['longestStreak'] as num?)?.toInt() ?? 0;
    if (streak > currentBest) {
      await _userRef(uid).update({'longestStreak': streak});
    }
  }

  Future<Map<String, HabitLog>> _fetchLogsForStreak(String uid, {required int days}) async {
    final end = AppDateUtils.today();
    final start = end.subtract(Duration(days: days));
    final snap = await _logsRef(uid)
        .where('date', isGreaterThanOrEqualTo: AppDateUtils.toDateKey(start))
        .where('date', isLessThanOrEqualTo: AppDateUtils.toDateKey(end))
        .get();
    return {for (final d in snap.docs) d.id: HabitLog.fromFirestore(d)};
  }
}
