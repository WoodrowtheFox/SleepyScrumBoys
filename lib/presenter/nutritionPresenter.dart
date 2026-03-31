import 'package:flutter_application_1/model/nutritionModel.dart';

class NutritionRecordPresenter {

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
}
