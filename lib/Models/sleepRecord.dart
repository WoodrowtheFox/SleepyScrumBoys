import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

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

  static final _db = FirebaseDatabase.instance.ref();
  static final _auth = FirebaseAuth.instance;

  static DateTime setDateTime(int year, int month, int day, int hour, int minute){
    return DateTime(year, month, day, hour, minute);
  }

  static Future<void> addRecord(DateTime wakeupTime, int sleepQuality, bool hadDream, bool wasNightmare, String dreamDescription, int wakeupFeeling) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    final newRef = _db.child('records/$userId').push();
    await newRef.set({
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

    final snapshot = await _db.child('records/$userId').get();
    final List<Record> records = [];

    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      data.forEach((key, value) {
        records.add(Record(
          wakeupTime: value['wakeupTime'],
          sleepQuality: value['sleepQuality'],
          hadDream: value['hadDream'],
          wasNightmare: value['wasNightmare'],
          dreamDescription: value['dreamDescription'],
          wakeupFeeling: value['wakeupFeeling'],
        ));
      });
    }
    return records;
  }
}