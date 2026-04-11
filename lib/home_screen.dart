import 'dart:ffi';
import '../model/info_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../view/sleepRecord_view.dart';
import 'package:flutter/material.dart';
import '../presenter/sleepRecord_presenter.dart';
import '../model/sleep_calculator.dart';
import'../presenter/screen_time_presenter.dart';
import 'package:app_usage/app_usage.dart';
import '../presenter/level_presenter.dart';
import 'package:time_picker_spinner/time_picker_spinner.dart';
import '../presenter/notification_presenter.dart';

class HomeScreen extends StatefulWidget{
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => MainScreen();
}

class MainScreen extends State<HomeScreen>{
  final ScreenTimePresenter screenTimePresenter = ScreenTimePresenter();
  final RecordPresenter  recordPresenter = RecordPresenter();
  final LevelPresenter levelPresenter = LevelPresenter();
  final InfoModel model = InfoModel();
  final NotificationPresenter notificationPresenter = NotificationPresenter();

  List<AppUsageInfo>? times;

  final SleepCalculator calc = SleepCalculator(desiredSleepTime: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, TimeOfDay(hour: 22, minute: 0).hour, TimeOfDay(hour: 22, minute: 0).minute), 
  desiredWakeUpTime: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().add(const Duration(days: 1)).day, TimeOfDay(hour: 6, minute: 0).hour, TimeOfDay(hour: 22, minute: 0).minute), desiredSleepDuration: 8);

  final dream = TextEditingController();
  final time = TextEditingController();

  TimeOfDay waketime = TimeOfDay.now();

  List<int> rating = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];

  List<bool> boolvals = [false, true];

  DateTime wakeupTime = DateTime.now(); 
  int? sleepQuality; 
  bool? hadDream; 
  bool? wasNightmare; 
  String? dreamDescription; 
  int? wakeupFeeling;

  void _AddSleepRecord() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Enter your sleep record'),
          content: SizedBox(
            height: 500,
            width: 100, 
            child: ListView(
            children: <Widget>[
              Text("When did you wake up?", style: TextStyle(fontSize: 18)),
              Text("Selected Time: ${waketime.hour}:${waketime.minute}", style: TextStyle(fontSize: 18)),
              TextButton(
              onPressed: () async {
                final TimeOfDay? timeOfDay = await showTimePicker(
                    context: context, 
                    initialTime: waketime,
                    initialEntryMode: TimePickerEntryMode.dial,);
                  if(timeOfDay != null){
                    setDialogState(() {waketime = timeOfDay;});}
              },
              child: const Text('Enter Time'),
              ),
              Text("What was your Sleep Quality?", style: TextStyle(fontSize: 18)),
              SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<int>(
                hint: const Text(
                  'Please select from 1-10',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: sleepQuality,
                  onChanged: (value){
                    setDialogState(() {
                      sleepQuality = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<int>(
                      value: 0,
                      child: Text('Please select from 1-10'),
                    ),
                    ...rating.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
                Text("Did you have a Dream?", style: TextStyle(fontSize: 18)),
                SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<bool>(
                hint: const Text(
                  'Please select true or false',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: hadDream,
                  onChanged: (value){
                    setDialogState(() {
                      hadDream = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<bool>(
                      value: null,
                      child: Text('Please select true or false'),
                    ),
                    ...boolvals.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
                Text("If you did, was it a nightmare?", style: TextStyle(fontSize: 18)),
                SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<bool>(
                hint: const Text(
                  'Please select true or false',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: wasNightmare,
                  onChanged: (value){
                    setDialogState(() {
                      wasNightmare = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<bool>(
                      value: null,
                      child: Text('Please select true or false'),
                    ),
                    ...boolvals.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
              TextField(
                controller: dream,
                autofocus:  true,
                decoration: 
                const InputDecoration(
                  hintText: 'Please describe your dream',
                  contentPadding: EdgeInsets.symmetric(vertical: 25.0, horizontal: 10.0),
                ),
                onChanged: (value){
                dreamDescription = value;
                }
              ),
              Text("How did you feel waking up?", style: TextStyle(fontSize: 18)),
              SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<int>(
                hint: const Text(
                  'Please select from 1-10',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: wakeupFeeling,
                  onChanged: (value){
                    setDialogState(() {
                      wakeupFeeling = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<int>(
                      value: 0,
                      child: Text('Please select from 1-10'),
                    ),
                    ...rating.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
              TextButton(
              onPressed: () async{
                  wakeupTime = DateTime(wakeupTime.year, wakeupTime.month, wakeupTime.day, waketime.hour, waketime.minute);
                  await recordPresenter.addRecord(wakeupTime, sleepQuality ?? 5, hadDream?? false, wasNightmare ?? false, dreamDescription ?? '', wakeupFeeling ?? 5);
                  //For added to a users level
                  await levelPresenter.updatelevel(250);

                  final bedtime = calc.optimalSleepTime(); // Calculate optimal bedtime based on the new sleep record
                  final demoTime = DateTime.now().add(const Duration(minutes: 1)); // For testing purposes, set the bedtime notification to trigger in 5 seconds

                  await notificationPresenter.scheduleBedtimeNotification(demoTime);// schedule bedtime notification based on the new sleep record 
                  setState((){});
                  Navigator.pop(context);
              },
              child: const Text('Add Your Sleep Record'),
            ),
            ],
          ),
        ),
        );
      },
    );
  });
}
  void displayinfo(){
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
        return AlertDialog(
          title: Text('Helpful Sleep Info'),
          content: SizedBox(
            height: 500,
            width: 100, 
            child: ListView(
            children: <Widget>[
              SizedBox(
                height: 400,
                width: 75,
                child : ListView.builder(
                itemCount: model.info.length,
                itemBuilder: (context, index){
                  return ListTile(
                    title: Text(model.info[index]),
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


  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Bedtime:',
          style: TextStyle(
          fontSize: 30.0, 
          fontWeight: FontWeight.bold,)
        ),
        automaticallyImplyLeading: false,
    ),
    body: Padding(
      padding: const EdgeInsets.all(24.0),
      child: ListView(
        children: [
          //This is where relevant data will appear
          SizedBox(height: 300),
          Divider(color: Theme.of(context).dividerColor, indent: 12, endIndent: 12,),
          SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _AddSleepRecord(),
            icon: Icon(Icons.add, color: Theme.of(context).colorScheme.onPrimary, size: 20),
            label: Text('Add a Sleep Record', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontSize: 20)), 
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => displayinfo(),
            icon: Icon(Icons.bed, color: Theme.of(context).colorScheme.onPrimary, size: 20),
            label: Text('Sleep Info', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontSize: 20)), 
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    ),
    );
  }
}