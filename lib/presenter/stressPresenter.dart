import '../model/stressModel.dart';

class StressPresenter {
  Future<void> addStressEntry(double stressLevel) async {
    final entry = StressEntry(
      stressLevel: stressLevel,
      date: DateTime.now(),
    );
    await StressEntry.addStressEntry(entry);
  }

  Future<List<StressEntry>> fetchStressEntries() async {
    return await StressEntry.fetchStressEntries();
  }
}