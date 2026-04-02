import 'package:app_usage/app_usage.dart';
import '../model/screen_time_model.dart';
import '../model/screen_goal_model.dart';

final List<ScreenTime> _times = [];
final List<ScreenGoal> _goal = [];

class ScreenTimePresenter {

  List<ScreenTime> get times => _times;

  List<ScreenGoal> get goal => _goal;

  Future<void> loadtimes() async {
    final times = await ScreenTime.fetchUsage();
    _times
    ..clear()
    ..addAll(times);
  }

  Future<void> loadgoal() async {
    final goal = await ScreenGoal.fetchGoals();
    _goal
    ..clear()
    ..addAll(goal);
  }

  Future<void> addscreentime(List<AppUsageInfo> usage) async {
    List<String> appname = [];
    List<String> apptime = [];

    for(AppUsageInfo i in usage){
      appname.add(i.appName);
      apptime.add(i.usage.toString());
    }

    await ScreenTime.addUsage(usage);
    _times.add(ScreenTime(appname: appname, apptime: apptime));
  }
  
  Future<void> updateusage(List<AppUsageInfo> usage) async {
    await ScreenTime.updateUsage(usage);
  }

  Future<void> setscreen_time_goal(int screen_time_goal) async {
    if(_goal.isEmpty){await ScreenGoal.addgoal(screen_time_goal);}
    else{await ScreenGoal.updategoal(screen_time_goal);}
  }
}