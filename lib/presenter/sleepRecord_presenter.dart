import '../model/sleepRecord.dart';

final List<Record> _records = [];

class RecordPresenter {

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

  Record? getRecord(int index) {
  if (index < 0 || index >= _records.length) return null;
  return _records[index];
  }

  DateTime getRecordDate(int index) {
    final record = getRecord(index);
    return DateTime(
      record!.wakeupTime.year,
      record.wakeupTime.month,
      record.wakeupTime.day,
    );
  }

  Future<void> deleteentry(Record record) async {
    await Record.deleteentry(record);
    records.remove(record);
  }

  int get totalRecords => _records.length;
}