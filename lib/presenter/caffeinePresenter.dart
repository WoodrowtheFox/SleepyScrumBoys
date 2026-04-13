import 'package:flutter_application_1/model/caffeineModel.dart';

class CaffeineEntryPresenter {

  Future<void> addCaffeineEntry(double caffeineAmount) async {
    final CaffeineEntry entry = CaffeineEntry(
      caffeineAmount: caffeineAmount
    , date: DateTime.now());
    await CaffeineEntry.addCaffeineEntry(entry);
  }

  Future<void> removeCaffeineEntry(String entry) async {
    await CaffeineEntry.removeCaffeineEntry(entry);
  }

  Future<List<String>> fetchCaffeineEntries() async {
    final entries = await CaffeineEntry.fetchCaffeineEntries();
    return entries?.whereType<CaffeineEntry>().map((entry) => '${entry.caffeineAmount} mg on ${entry.date!.toLocal()}').toList() ?? [];
  }

  Future<void> loadCaffeineEntries() async {
    await fetchCaffeineEntries();
  }
}