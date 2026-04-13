import 'package:flutter_application_1/model/nutritionModel.dart';

final List<NutritionRecord> _nutrition_records = [];

class NutritionRecordPresenter {

  List<NutritionRecord> get nutrition => _nutrition_records;

  Future<void> addNutritionRecord(double satietyScale, double qualityScale, DateTime date, 
  bool wasHighFat, bool wasHighSugar, bool wasHighProtein) async {
    final NutritionRecord record = NutritionRecord(
      satietyScale: satietyScale,
      qualityScale: qualityScale,
      date: date,
      wasHighFat: wasHighFat,
      wasHighSugar: wasHighSugar,
      wasHighProtein: wasHighProtein
    );
    await NutritionRecord.addNutritionRecord(record);
  }

  Future<void> loadnutritionrecords () async {
    final nutrition = await NutritionRecord.fetchNutritionRecords();
    _nutrition_records
    ..clear()
    ..addAll(nutrition);
  }
  Future<void> deleteNutritionRecord(NutritionRecord record) async {
    await NutritionRecord.deleteNutritionRecord(record);
    nutrition.remove(record);
  }
}
