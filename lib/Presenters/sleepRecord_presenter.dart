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

  Future<void> addRecord() async {
    
  }
}