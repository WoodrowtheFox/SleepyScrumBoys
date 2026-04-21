import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/model/level_model.dart';
import 'profile_model.dart';
import 'daily_model.dart';
import 'screen_time_model.dart';
import 'sleepRecord.dart';

class BadgeModel {

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<List<ScreenTime>> fetchUsage() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('screen_time')
      .where('userID', isEqualTo: userId)
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ScreenTime(
        appname: List<String>.from(data['screen_totals']),
        apptime: List<String>.from(data['screen_names']),
        date: (data['date'] as Timestamp).toDate(),
      );
    }).toList();
  }

  static Future<List<LevelModel>> fetchlevels() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('level')
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return LevelModel(
        level: data['curr_level'] ?? 0,
        rank: data['rank']
      );
    }).toList();
  }

  static Future<List<ProfileModel>> fetchUserData() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('profile')
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ProfileModel(
        name: data['name'] ?? '',
        age: data['age'] ?? '',
        weight: data['weight'] ?? '',
        height: data['height'] ?? '',
      );
    }).toList();
}
  static Future<List<DailyModel>> fetchDailydata() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('daily')
      .where('userID', isEqualTo: userId)
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return DailyModel(
        date: (data['date'] as Timestamp?)?.toDate(),
        total_nap_time: data['total_nap_time'] ?? 0,
        meals: (data['meals'] as Map<String, dynamic>?)?.map((key,value) => MapEntry(key, (value as Timestamp).toDate())),
        quality: (data['quality'] as List<dynamic>?)?.map((e) => e as double).toList(),
        caffeine_amount: data['caffeine_amount'] ?? 0,
        caffeine_last_consumed: (data['caffeine_last'] as Timestamp?)?.toDate(),
        stressLevel: data['stresslevel'] ?? 0.0,
      );
    }).toList();
}

  static Future<List<SleepRecord>> fetchRecords() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('records')
      .where('userID', isEqualTo: userId)
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return SleepRecord(
        BedTime: (data['wakeupTime'] as Timestamp?)?.toDate().subtract(const Duration(hours: 8)) ?? DateTime.now().subtract(const Duration(hours: 8)),
        sleepTime: (data['sleepTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
        wakeupTime: (data['wakeupTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
        sleepQuality: data['sleepQuality'] as int? ?? 0,
        hadDream: data['hadDream'] as bool? ?? false,
        wasNightmare: data['wasNightmare'] as bool? ?? false,
        dreamDescription: data['dreamDescription'] as String? ?? '',
        wakeupFeeling: data['wakeupFeeling'] as int? ?? 0,
      );
    }).toList();
  }
}