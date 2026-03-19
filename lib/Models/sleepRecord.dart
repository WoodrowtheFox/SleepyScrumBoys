import 'time_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class Record{
  int sleepQuality;
  bool hadDream;
  bool wasNightmare;
  String dreamDescription;
  int wakeupFeeling;
  
  Record({
    required this.sleepQuality,
    this.hadDream = false,
    this.wasNightmare = false,
    required this.dreamDescription,
    required this.wakeupFeeling
  });

  static final _db = FirebaseDatabase.instance.ref();
  static final _auth = FirebaseAuth.instance;

  static Future<void> addRecord(int sleepQuality, bool hadDream, bool wasNightmare, String dreamDescription, int wakeupFeeling) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    final newRef = _db.child('records/$userId').push();
    await newRef.set({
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