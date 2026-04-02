import 'package:app_usage/app_usage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/model/screen_time_model.dart';
import '../presenter/screen_time_presenter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:usage_tracker/usage_tracker.dart';

class ScreenTimeView extends StatefulWidget {
  const ScreenTimeView({super.key});

  @override
  State<ScreenTimeView> createState() => _Times();
}

final ScreenTimePresenter screenTimePresenter = ScreenTimePresenter();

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
      await screenTimePresenter.loadgoal();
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
    String date = time.date.toString();
    final screen_totals = time.appname;
    final screen_time = time.apptime;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
        return AlertDialog(
          title: Text('Screen Time For: ' + date),
          content: SizedBox(
            height: 300,
            width: 75, 
            child: ListView(
            children: <Widget>[
              SizedBox(
                height: 30,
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
              onPressed: () {
                  setState((){});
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
    if(screenTimePresenter.times.isEmpty){screenTimePresenter.addscreentime(times ?? []);}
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
  }

  void setgoal(){
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Stress Entry'),
          content: SizedBox(
            height: 100,
            width: 75, 
            child: ListView(
            children: <Widget>[
              Text('What is your screen time goal?'),
              SizedBox(
                height: 30,
                width: 75,
                child : TextField(
                controller: goal_cont,
                autofocus:  true,
                decoration: 
                const InputDecoration(
                  hintText: 'Enter in hours',
                  contentPadding: EdgeInsets.symmetric(vertical: 25.0, horizontal: 10.0),
                ),
                onChanged: (value){
                goal = int.tryParse(value);
                }
              ),
                ),
              TextButton(
              onPressed: () async{
                  screenTimePresenter.setscreen_time_goal(goal ?? 0);
                  setState((){goal = goal;});
                  Navigator.pop(context);
              },
              child: const Text('Set Goal'),
            ),
            ],
          ),
        ),
        );
      },
    );
  });
  }
  @override
  Widget build(BuildContext context){
    final times = screenTimePresenter.times;

    if(screenTimePresenter.goal.isNotEmpty){
      goal = screenTimePresenter.goal[0].goal_time;
    }
    else{goal = 0;}

    return Scaffold(
      appBar: AppBar(title: Text('Screen Time Goal: ' + goal.toString()),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.energy_savings_leaf
          ),
          onPressed: () => getUsageStats(),
          ),
          IconButton(
          icon: const Icon(
            Icons.alarm
          ),
          onPressed: () => setgoal(),
          ),],),
      body: 
        _isLoading
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
        itemCount: times.length,
        itemBuilder: (context, index){
          final time = times[index];
          return ElevatedButton.icon(
            onPressed: () => showusagetime(index),
            icon: const Icon(Icons.add, color: Colors.black, size: 20),
            label: const Text('See your Screen Time', style: TextStyle(color: Colors.black, fontSize: 20)), 
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
            ),);
        },
      ),
    );
  } 
}