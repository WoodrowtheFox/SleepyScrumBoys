import '../model/daily_model.dart';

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
    await LoadDailies();
  }

  Future<DailyModel?> getDaily(int index) async {
    if (index < 0 || index >= _dailies.length) return null;
    return _dailies[index];
  }

  Future<void> addDaily(DateTime date, int total_nap_time, Map<String, DateTime> meals, double quality, double caffeine_amount, DateTime caffeine_last_consumed, double stresslevel) async {
    await DailyModel.addDaily(date, total_nap_time, meals, quality, caffeine_amount, caffeine_last_consumed, stresslevel);
    _dailies.add(DailyModel(
      date: date, 
      total_nap_time : total_nap_time, 
      meals : meals, 
      quality : [quality], 
      caffeine_amount : caffeine_amount, 
      caffeine_last_consumed : caffeine_last_consumed,
      stressLevel : stresslevel
    ));
  }

  Future<void> deleteDaily(DailyModel entry) async {
    await DailyModel.deletedaily(entry);
    dailies.remove(entry);
  }

  Future<void> updateDaily(DateTime date ,int addtonap, String mealname, DateTime mealtime, double addedquality, double addedCaffiene, DateTime caffeine_last_consumed, double stresslevel) async {
    await DailyModel.updateDaily(date, addtonap, mealname, mealtime, addedquality, addedCaffiene, caffeine_last_consumed, stresslevel);
  }
}