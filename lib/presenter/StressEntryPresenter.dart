import 'package:flutter/foundation.dart';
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

  Future<void> addEntry(double stressLevel) async {
    final entry = StressEntry(
      stressLevel: stressLevel,
      date: DateTime.now(),
    );
    await StressEntry.addEntry(entry);
    _entries.add(entry);
  }
}