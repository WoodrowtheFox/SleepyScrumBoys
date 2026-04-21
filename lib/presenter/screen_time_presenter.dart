import 'package:app_usage/app_usage.dart';
import '../model/screen_time_model.dart';

final List<ScreenTime> _times = [];

class ScreenTimePresenter {

  List<ScreenTime> get times => _times;

  Future<void> loadtimes() async {
    final times = await ScreenTime.fetchUsage();
    _times
    ..clear()
    ..addAll(times);
  }

  Future<void> addscreentime(List<AppUsageInfo> usage) async {
    List<String> appname = [];
    List<String> apptime = [];

    for(AppUsageInfo i in usage){
      appname.add(i.appName);
      apptime.add(i.usage.inHours.toString() + ' Hours and ' + i.usage.inMinutes.toString() + ' Minutes');
    }

    await ScreenTime.addUsage(appname, apptime);
    _times.add(ScreenTime(appname: appname, apptime: apptime, date: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)));
  }
  
  Future<void> updateusage(List<AppUsageInfo> usage) async {
    List<String> appname = [];
    List<String> apptime = [];

    for(AppUsageInfo i in usage){
      appname.add(i.appName);
      apptime.add(i.usage.inHours.toString() + ' Hours and ' + i.usage.inMinutes.toString() + ' Minutes');
    }
    await ScreenTime.updateUsage(appname, apptime);
     _times.removeWhere((item) => item.date == DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day));
    _times.add(ScreenTime(appname: appname, apptime: apptime, date: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)));

  }
}