import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class SleepRecord{
  DateTime wakeupTime;
  int sleepQuality;
  bool hadDream;
  bool wasNightmare;
  String dreamDescription;
  int wakeupFeeling;
  
  SleepRecord({
    required this.wakeupTime,
    required this.sleepQuality,
    this.hadDream = false,
    this.wasNightmare = false,
    required this.dreamDescription,
    required this.wakeupFeeling,
  });

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static DateTime setDateTime(int year, int month, int day, int hour, int minute){
    return DateTime(year, month, day, hour, minute);
  }

  static Future<void> addRecord(DateTime wakeupTime, int sleepQuality, bool hadDream, bool wasNightmare, String dreamDescription, int wakeupFeeling) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    await _firestore.collection('records').add({
      'userID' :userId,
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