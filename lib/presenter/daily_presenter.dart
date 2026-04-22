import '../model/daily_model.dart';
import 'package:flutter/material.dart';
import '../view/caffeineView.dart';
import '../view/nutritionView.dart';
import '../view/stressView.dart';

final List<DailyModel> _dailies = [];

class DailyPresenter {
  
  List<DailyModel> get dailies => _dailies;

  Future<void> loadDaily() async {
    final fetched = await DailyModel.fetchDailydata();
    _dailies
      ..clear()
      ..addAll(fetched);
  }

  Future<void> LoadDailies() async {
    await loadDaily();
  }

  DailyModel? getDaily(int index) {
    if (index < 0 || index >= _dailies.length) return null;
    return _dailies[index];
  }

  Future<void> updateDaily(DateTime date ,int addtonap, String mealname, DateTime mealtime, double addedquality, double addedCaffiene, DateTime caffeine_last_consumed, double stresslevel) async {
    await DailyModel.updateDaily(date, addtonap, mealname, mealtime, addedquality, addedCaffiene, caffeine_last_consumed, stresslevel);
  }

  void navigateToCaffeine(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CaffeineEntryScreen()));
  }

  void navigateToStress(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StressEntryScreen()));
  }

  void navigateToNutrition(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NutritionEntryScreen()));
  }
}
