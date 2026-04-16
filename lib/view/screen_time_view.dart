import 'package:app_usage/app_usage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/model/screen_time_model.dart';
import '../presenter/screen_time_presenter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:usage_tracker/usage_tracker.dart';
import '../presenter/level_presenter.dart';

class ScreenTimeView extends StatefulWidget {
  const ScreenTimeView({super.key});

  @override
  State<ScreenTimeView> createState() => _Times();
}

final ScreenTimePresenter screenTimePresenter = ScreenTimePresenter();
final LevelPresenter levelPresenter = LevelPresenter();

class _Times extends State<ScreenTimeView> {
  bool _isLoading = true;

  List<AppUsageInfo>? times;

  int? goal;

  final goal_cont = TextEditingController();

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().firstWhere((user) => user != null); 
    _loadTimes();
  }

  Future<void> _loadTimes() async {
    try {
      await screenTimePresenter.loadtimes();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  void showusagetime(int index){
    final time = screenTimePresenter.times[index];
    final screen_totals = time.appname;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
        return AlertDialog(
          title: Text('Total Screen Time'),
          content: SizedBox(
            height: 500,
            width: 100, 
            child: ListView(
            children: <Widget>[
              SizedBox(
                height: 400,
                width: 75,
                child : ListView.builder(
                itemCount: screen_totals.length,
                itemBuilder: (context, index){
                  return ListTile(
                    title: Text(time.appname[index]),
                      subtitle: Text(time.apptime[index]),
          );
        },
      ),),
              TextButton(
              onPressed: () async {
                  setState((){});
                  //For added to a users level
                  await levelPresenter.updatelevel(15);
                  Navigator.pop(context);
              },
              child: const Text('Close'),
            ),
            ],
          ),
        ),
        );
      },
    );
  });
}
  void getUsageStats() async {
    final hasPermission = await UsageTracker.hasPermission();

    if (hasPermission) {
    //For added to a users level
    await levelPresenter.updatelevel(150);
    try {
      final DateTime endDate = DateTime.now();
      final DateTime startDate = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
      final List<AppUsageInfo> infoList =
          await AppUsage().getAppUsage(startDate, endDate);
      setState(() {
        times = infoList;
      });
    } catch (exception) {
      setState(() {
        times = [];
      });
    }
    bool istrue = true;
    for(ScreenTime i in screenTimePresenter.times){
      if(i.date == DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)){
        istrue = false;
      }
    }
    if(istrue){screenTimePresenter.addscreentime(times ?? []);}
    else{
    for(ScreenTime i in screenTimePresenter.times){
      if(i.date == DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)){
        screenTimePresenter.updateusage(times ?? []);
      }
    }}
  }
  else {
    await UsageTracker.requestPermission();
  }
  _loadTimes();
  }
  @override
  Widget build(BuildContext context){
    final times = screenTimePresenter.times;

    return Scaffold(
      appBar: AppBar(title: Text('Screen Time: Refresh --->'),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.energy_savings_leaf
          ),
          onPressed: () => getUsageStats(),
          ),],),
      body: 
        _isLoading
        ? const Center(child: CircularProgressIndicator())
        : ListView.separated(
        itemCount: times.length,
        separatorBuilder: (context, index) => const SizedBox(height: 30),
        itemBuilder: (context, index){
          final time = times[index];
          final date = time.date.year.toInt().toString() + '/' + time.date.month.toInt().toString() + '/' + time.date.day.toInt().toString();
          return SizedBox(
          height: 75,
          child: ElevatedButton.icon(
            onPressed: () => showusagetime(index),
            icon: const Icon(Icons.remove_red_eye_outlined, size: 20),
            label: Text('See your Screen Time for: ' + date , style: TextStyle(fontSize: 20, color: Colors.black)), 
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),));
        },
      ),
    );
  } 
}