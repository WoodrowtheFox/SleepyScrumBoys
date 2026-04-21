import '../model/sleepRecord.dart';

final List<SleepRecord> _records = [];

class RecordPresenter {

  List<SleepRecord> get records => _records;

  Future<void> loadRecords() async {
    final fetched = await SleepRecord.fetchRecords();
    _records
      ..clear()
      ..addAll(fetched);
  }

  Future<void> addRecord(DateTime Bedtime,DateTime sleepTime, DateTime wakeupTime, int sleepQuality, bool hadDream, bool wasNightmare, String dreamDescription, int wakeupFeeling) async {
      await SleepRecord.addRecord(Bedtime, sleepTime, wakeupTime, sleepQuality, hadDream, wasNightmare, dreamDescription, wakeupFeeling);
      _records.add(SleepRecord(
        BedTime: Bedtime,
        sleepTime: sleepTime,
        wakeupTime: wakeupTime,
        sleepQuality: sleepQuality,
        hadDream: hadDream,
        wasNightmare: wasNightmare,
        dreamDescription: dreamDescription,
        wakeupFeeling: wakeupFeeling,
        ));
  }

  SleepRecord? getRecord(int index) {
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

  Future<void> deleteentry(SleepRecord record) async {
    await SleepRecord.deleteentry(record);
    records.remove(record);
  }

  int get totalRecords => _records.length;
}