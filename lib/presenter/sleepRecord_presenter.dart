import '../model/sleepRecord.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final List<Record> _records = [];

class RecordPresenter {
  static final _firestore = FirebaseFirestore.instance;

  List<Record> get records => _records;

  Future<void> loadRecords() async {
    final fetched = await Record.fetchRecords();
    _records
      ..clear()
      ..addAll(fetched);
  }

  Future<void> addRecord(DateTime wakeupTime, int sleepQuality, bool hadDream, bool wasNightmare, String dreamDescription, int wakeupFeeling) async {
      await Record.addRecord(wakeupTime, sleepQuality, hadDream, wasNightmare, dreamDescription, wakeupFeeling);
      _records.add(Record(
        wakeupTime: wakeupTime, 
        sleepQuality: sleepQuality,
        hadDream: hadDream,
        wasNightmare: wasNightmare,
        dreamDescription: dreamDescription,
        wakeupFeeling: wakeupFeeling,
        ));
  }

  Future<void> deleteentry(String date) async {
    var result = await _firestore
    .collection('records')
    .where('wakeupTime', isEqualTo: date)
    .limit(1)
    .get();

    for (var doc in result.docs) {
      await doc.reference.delete();
    }
  }

  int get totalRecords => _records.length;
}