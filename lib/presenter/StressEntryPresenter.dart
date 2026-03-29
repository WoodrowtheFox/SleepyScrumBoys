import '../model/stressEntryModel.dart';

class StressEntryPresenter {

  final List<StressEntry> _entries = [];

  List<StressEntry> get entries => _entries;

  Future<void> loadEntries() async {
    final fetched = await StressEntry.fetchEntries();
    _entries
      ..clear()
      ..addAll(fetched);
  }

  Future<void> addEntry(DateTime date, double stressLevel) async {
    final entry = StressEntry(
      stressLevel: stressLevel,
      date: date,
    );
    await StressEntry.addEntry(entry);
    _entries.add(entry);
  }

  Future<void> deleteentry(StressEntry entry) async {
    await StressEntry.deleteentry(entry);
  }
}