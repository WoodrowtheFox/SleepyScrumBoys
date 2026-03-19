import '../Models/sleepRecord.dart';

final List<Record> _records = [];

class RecordPresenter {

  List<Record> get records => _records;

  Future<void> loadAssignments() async {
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

  int get totalRecords => _records.length;
}