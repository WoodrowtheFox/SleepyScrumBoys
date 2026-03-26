import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Record{
  DateTime wakeupTime;
  int sleepQuality;
  bool hadDream;
  bool wasNightmare;
  String dreamDescription;
  int wakeupFeeling;
  
  Record({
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
    
    await _firestore.collection('records').doc(userId).set({
      'wakeupTime': wakeupTime,
      'sleepQuality': sleepQuality,
      'hadDream': hadDream,
      'wasNightmare': wasNightmare,
      'dreamDescription': dreamDescription,
      'wakeupFeeling': wakeupFeeling,
    });
  }

  static Future<List<Record>> fetchRecords() async {
  final userId = _auth.currentUser?.uid;
  if (userId == null) return [];

  final doc = await _firestore.collection('records').doc(userId).get();
  final List<Record> records = [];

  if (doc.exists) {
    final data = doc.data();
    if (data == null) return records;

    return [
      Record(
        wakeupTime: (data['wakeupTime'] as Timestamp?)?.toDate() ?? DateTime.now(),
        sleepQuality: data['sleepQuality'] as int? ?? 0,
        hadDream: data['hadDream'] as bool? ?? false,
        wasNightmare: data['wasNightmare'] as bool? ?? false,
        dreamDescription: data['dreamDescription'] as String? ?? '',
        wakeupFeeling: data['wakeupFeeling'] as int? ?? 0,
      )
    ];
  }
  return records;
}
}