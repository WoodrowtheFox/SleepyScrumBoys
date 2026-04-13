import '../model/daily_model.dart';

final List<DailyModel> _dailys = [];

class DailyPresenter {
  
  List<DailyModel> get dailys => _dailys;

  Future<void> loadDaily() async {
    final fetched = await DailyModel.fetchDailydata();
    _dailys
      ..clear()
      ..addAll(fetched);
  }

  Future<void> addDaily(DateTime date, int total_nap_time, Map<String, DateTime> meals, double quality, double caffeine_amount, DateTime caffeine_last_consumed, double stresslevel) async {
    await DailyModel.addDaily(date, total_nap_time, meals, quality, caffeine_amount, caffeine_last_consumed, stresslevel);
    _dailys.add(DailyModel(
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
    dailys.remove(entry);
  }

  Future<void> updateDaily(DateTime date ,int addtonap, String mealname, DateTime mealtime, double addedquality, double addedCaffiene, DateTime caffeine_last_consumed, double stresslevel) async {
    await DailyModel.updateDaily(date, addtonap, mealname, mealtime, addedquality, addedCaffiene, caffeine_last_consumed, stresslevel);
  }
}