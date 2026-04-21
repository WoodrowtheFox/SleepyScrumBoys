import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/sleep_calculator.dart';
import 'package:flutter/material.dart';

class SleepRecord{
  DateTime BedTime;
  DateTime sleepTime;
  DateTime wakeupTime;
  int sleepQuality;
  bool hadDream;
  bool wasNightmare;
  String dreamDescription;
  int wakeupFeeling;
  
  SleepRecord({
    DateTime? BedTime,
    required this.sleepTime,
    required this.wakeupTime,
    required this.sleepQuality,
    this.hadDream = false,
    this.wasNightmare = false,
    required this.dreamDescription,
    required this.wakeupFeeling,
  }) : BedTime = BedTime ?? _defaultBedTime();


  static DateTime _defaultBedTime() {
    final now = DateTime.now();
    final hour = int.parse(_getPMTime(calc.optimalSleepTime().hour));
    final minute = int.parse(_getPMTime(calc.optimalSleepTime().minute));
    return DateTime(now.year, now.month, now.day, hour, minute);
  }

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;
  TimeOfDay waketime = TimeOfDay.now();
  static final SleepCalculator calc = SleepCalculator(desiredSleepTime: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, TimeOfDay(hour: 22, minute: 0).hour, TimeOfDay(hour: 22, minute: 0).minute), 
  desiredWakeUpTime: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().add(const Duration(days: 1)).day, TimeOfDay(hour: 6, minute: 0).hour, TimeOfDay(hour: 22, minute: 0).minute), desiredSleepDuration: 8);

  static DateTime setDateTime(int year, int month, int day, int hour, int minute){
    return DateTime(year, month, day, hour, minute);
  }

  static String _getPMTime (int time) {
    return ["12", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11"][time % 12];
  }

  static Future<void> addRecord(DateTime BedTime, DateTime sleepTime, DateTime wakeupTime, int sleepQuality, bool hadDream, bool wasNightmare, String dreamDescription, int wakeupFeeling) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    await _firestore.collection('records').add({
      'userID' :userId,
      'BedTime': BedTime,
      'sleepTime' : sleepTime,
      'wakeupTime': wakeupTime,
      'sleepQuality': sleepQuality,
      'hadDream': hadDream,
      'wasNightmare': wasNightmare,
      'dreamDescription': dreamDescription,
      'wakeupFeeling': wakeupFeeling,
    });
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
        BedTime: (data['BedTime'] as Timestamp?)?.toDate() ?? DateTime.now().subtract(const Duration(hours: 8)),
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

  static Future<void> deleteentry(SleepRecord record) async {
    var result = await _firestore
    .collection('records')
    .where('wakeupTime', isEqualTo: record.wakeupTime)
    .limit(1)
    .get();

    for (var doc in result.docs) {
      await doc.reference.delete();
    }
  }
}