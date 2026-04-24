import 'dart:ffi';
import 'package:flutter_application_1/view/daily_view.dart';
import 'package:flutter_dropdown_alert/alert_controller.dart';
import 'package:flutter_dropdown_alert/model/data_alert.dart';
import '../model/info_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../presenter/sleepRecord_presenter.dart';
import '../model/sleep_calculator.dart';
import '../model/sleepRecord.dart';
import'../presenter/screen_time_presenter.dart';
import 'package:app_usage/app_usage.dart';
import '../presenter/level_presenter.dart';
import 'package:time_picker_spinner/time_picker_spinner.dart';
import 'package:fl_chart/fl_chart.dart';
import '../presenter/notification_presenter.dart';
import '../view/calendar_screen.dart';
import '../view/daily_view.dart';
import '../view/screen_time_view.dart';
import '../view/leaderboard_view.dart';
import '../view/badge_view.dart';


enum ChartMetric { quality, wakeupTime, sleepTime, duration }
enum TimeFrame { week, month }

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

  String _getPMTime (int time) {
    return ["12", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11"][time % 12];
  }

  // State variables for chart metric and time frame selection:
  ChartMetric _selectedMetric = ChartMetric.quality;
  TimeFrame _selectedTimeFrame = TimeFrame.week;

  List<AppUsageInfo>? times;

  final SleepCalculator calc = SleepCalculator(desiredSleepTime: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, TimeOfDay(hour: 22, minute: 0).hour, TimeOfDay(hour: 22, minute: 0).minute), 
  desiredWakeUpTime: DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().add(const Duration(days: 1)).day, TimeOfDay(hour: 6, minute: 0).hour, TimeOfDay(hour: 22, minute: 0).minute), desiredSleepDuration: 8);

  final dream = TextEditingController();
  final time = TextEditingController();

  TimeOfDay waketime = TimeOfDay.now();
  TimeOfDay sleeptime = TimeOfDay.now();

  List<int> rating = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];

  List<bool> boolvals = [false, true];

  DateTime bedtimeHeader = DateTime.now().subtract(const Duration(hours: 8));

  DateTime BedTime = DateTime.now().subtract(const Duration(hours: 8));
  DateTime wakeupTime = DateTime.now(); 
  DateTime sleepTime = DateTime.now();
  int? sleepQuality; 
  bool? hadDream; 
  bool? wasNightmare; 
  String? dreamDescription; 
  int? wakeupFeeling;

  @override
  void initState() {
    super.initState();
    // This triggers the data fetch from Firestore immediately
    recordPresenter.loadRecords().then((_) {
      if (mounted) {
        setState(() {}); // Refresh the UI once data arrives
      }
    });
  }

  // Filter records based on selected time frame:
  List<SleepRecord> _getFilteredRecords() {
    final now = DateTime.now();
    final daysLimit = _selectedTimeFrame == TimeFrame.week ? 7 : 30;
    
    // Filter records within the time range and sort by date
    List<SleepRecord> filtered = recordPresenter.records.where((r) {return r.wakeupTime.isAfter(now.subtract(Duration(days: daysLimit)));}).toList();
    
    filtered.sort((a, b) => a.wakeupTime.compareTo(b.wakeupTime));
    return filtered;
  }

  // Get Y value for chart based on selected metric:
  double _getYValue(SleepRecord record) {
    if (_selectedMetric == ChartMetric.quality) {
      return record.sleepQuality.toDouble();
    } else if(_selectedMetric == ChartMetric.duration){
      return (record.wakeupTime.difference(record.sleepTime).inMinutes / 60.0).toDouble();
    } else if(_selectedMetric == ChartMetric.sleepTime){
      return record.sleepTime.hour + (record.sleepTime.minute / 60.0);
    } else {
      // Convert wakeup time to "hours since midnight" (e.g., 7:30 AM = 7.5)
      return record.wakeupTime.hour + (record.wakeupTime.minute / 60.0);
    }
  }
  
  // Build the line chart widget:
  Widget _buildSleepChart() {
    List<SleepRecord> data = _getFilteredRecords();

    if (data.isEmpty) {
      return const SizedBox(
        height: 300,
        child: Center(child: Text("No data for this period")),
      );
    }

    return SizedBox(
      height: 300,
      child: LineChart(
        LineChartData(
          minY: _selectedMetric == ChartMetric.quality ? 1 : null,
          maxY: _selectedMetric == ChartMetric.quality ? 10 : null,
          gridData: FlGridData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  // Show day/month on the X axis
                  if (value.toInt() >= 0 && value.toInt() < data.length) {
                    DateTime date = data[value.toInt()].wakeupTime;
                    return Text("${date.month}/${date.day}", style: const TextStyle(fontSize: 10));
                  }
                  return const Text("");
                },
              ),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 45,
                getTitlesWidget: (value, meta) {
                  if (_selectedMetric == ChartMetric.wakeupTime || _selectedMetric == ChartMetric.sleepTime) {
                    // Convert decimal hours → hour + minute
                    int hour = value.floor();
                    int minute = ((value - hour) * 60).round();

                    // Convert to 12-hour format
                    String period = hour < 12 ? "am" : "pm";
                    int displayHour = hour % 12;
                    if (displayHour == 0) displayHour = 12;

                    // Format minutes with leading zero
                    String minuteStr = minute.toString().padLeft(2, '0');

                    return Text(
                      "$displayHour:$minuteStr $period",
                      style: const TextStyle(fontSize: 10),
                    );
                  } else if(_selectedMetric == ChartMetric.duration){
                      if (value <= 0) {
                        return const Text("0h", style: TextStyle(fontSize: 10));
                      }

                      int hours = value.floor();
                      int minutes = ((value - hours) * 60).round();

                      return Text(
                        "${hours}h ${minutes.toString().padLeft(2, '0')}m",
                        style: const TextStyle(fontSize: 10),
                      );
                  }
                   else {
                    // Only show whole numbers for quality. 
                    // check if value is an integer so we don't draw labels between steps.
                    if (value % 1 != 0) return const SizedBox.shrink(); 
                    return Text(value.toInt().toString(), style: const TextStyle(fontSize: 10));
                  }
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: data.asMap().entries.map((e) {
                return FlSpot(e.key.toDouble(), _getYValue(e.value));
              }).toList(),
              isCurved: true,
              color: Theme.of(context).colorScheme.primary,
              barWidth: 4,
              belowBarData: BarAreaData(show: true, color: Theme.of(context).colorScheme.primary.withAlpha((0.2 * 255).round())),
            ),
          ],
        ),
      ),
    );
  }

  // Build the metric and time frame selection controls:
  Widget _buildControls() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ChoiceChip(
              label: const Text("Quality"),
              selectedColor: Theme.of(context).colorScheme.secondary,
              selected: _selectedMetric == ChartMetric.quality,
              onSelected: (s) => setState(() => _selectedMetric = ChartMetric.quality),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: 10),
            ChoiceChip(
              label: const Text("Wake Time"),
              selectedColor: Theme.of(context).colorScheme.secondary,
              selected: _selectedMetric == ChartMetric.wakeupTime,
              onSelected: (s) => setState(() => _selectedMetric = ChartMetric.wakeupTime),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: 10),
            ChoiceChip(
              label: const Text("Sleep Time"),
              selectedColor: Theme.of(context).colorScheme.secondary,
              selected: _selectedMetric == ChartMetric.sleepTime,
              onSelected: (s) => setState(() => _selectedMetric = ChartMetric.sleepTime),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            const SizedBox(width: 10),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ChoiceChip(
              label: const Text("Duration"),
              selectedColor: Theme.of(context).colorScheme.secondary,
              selected: _selectedMetric == ChartMetric.duration,
              onSelected: (s) => setState(() => _selectedMetric = ChartMetric.duration),
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ],
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: () => setState(() => _selectedTimeFrame = TimeFrame.week),
              child: Text("7 Days", style: TextStyle(fontWeight: _selectedTimeFrame == TimeFrame.week ? FontWeight.bold : FontWeight.normal)),
            ),
            TextButton(
              onPressed: () => setState(() => _selectedTimeFrame = TimeFrame.month),
              child: Text("30 Days", style: TextStyle(fontWeight: _selectedTimeFrame == TimeFrame.month ? FontWeight.bold : FontWeight.normal)),
            ),
          ],
        ),
      ],
    );
  }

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
              child: const Text('Click to Change Time'),
              ),
              Text("When did you go to sleep?", style: TextStyle(fontSize: 18)),
              Text("Selected Time: ${sleeptime.hour}:${sleeptime.minute}", style: TextStyle(fontSize: 18)),
              TextButton(
              onPressed: () async {
                final TimeOfDay? timeOfDay = await showTimePicker(
                    context: context, 
                    initialTime: waketime,
                    initialEntryMode: TimePickerEntryMode.dial,);
                  if(timeOfDay != null){
                    setDialogState(() {sleeptime = timeOfDay;});}
              },
              child: const Text('Click to Change Time'),
              ),
              Divider(color: Theme.of(context).dividerColor, indent: 12, endIndent: 12,),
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
                Divider(color: Theme.of(context).dividerColor, indent: 12, endIndent: 12,),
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
                Divider(color: Theme.of(context).dividerColor, indent: 12, endIndent: 12,),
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
                Divider(color: Theme.of(context).dividerColor, indent: 12, endIndent: 12,),
              Text("Please describe your dream", style: TextStyle(fontSize: 18)),
              TextField(
                controller: dream,
                autofocus:  true,
                decoration: 
                const InputDecoration(
                  hintText: 'Ex: I was flying over a city but then I fell and woke up right before hitting the ground.',
                  contentPadding: EdgeInsets.symmetric(vertical: 15.0, horizontal: 10.0),
                ),
                onChanged: (value){
                dreamDescription = value;
                }
              ),
              Divider(color: Theme.of(context).dividerColor, indent: 12, endIndent: 12,),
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
                Divider(color: Theme.of(context).dividerColor, indent: 12, endIndent: 12,),
              TextButton(
              onPressed: () async{
                  wakeupTime = DateTime(wakeupTime.year, wakeupTime.month, wakeupTime.day, waketime.hour, waketime.minute);
                  sleepTime = DateTime(sleepTime.year, sleepTime.month, sleepTime.day, sleeptime.hour, sleeptime.minute);
                  if(sleepTime.hour > 11){
                    sleepTime = DateTime(sleepTime.year, sleepTime.month, sleepTime.day - 1, sleeptime.hour, sleeptime.minute);
                  }
                  await recordPresenter.addRecord(BedTime, sleepTime, wakeupTime, sleepQuality ?? 5, hadDream?? false, wasNightmare ?? false, dreamDescription ?? '', wakeupFeeling ?? 5);
                  //For added to a users level
                  await levelPresenter.updatelevel(250);
                  AlertController.show("Points Notification", "You got 250 points!", TypeAlert.success);

                  final bedtime = calc.optimalSleepTime(); // Calculate optimal bedtime based on the new sleep record
                  final demoTime = DateTime.now().add(const Duration(minutes: 1)); // For testing purposes, set the bedtime notification to trigger in 5 seconds
                  
                  await notificationPresenter.scheduleBedtimeNotification(bedtime);// schedule bedtime notification based on the new sleep record 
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

  //Logic for the buttons that will switch screens (basically(exactly) the same as our main_navigation logic)
  int _selectedIndex = 0;

  void _onItemTapped(int index){
    setState(() {
       if (_selectedIndex == index && index == 1) { 
      }
      _selectedIndex = index;
    });
  }

  final List<Widget> screens = [
    const HomeScreen(),
    const CalendarScreen(),
  ];
  
  void showTimeCalculator(){
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Bedtime Calculator'),
          content: SizedBox(
            height: 500,
            width: 100, 
            child: ListView(
            children: <Widget>[
              Text("What time do you want to wake up?", style: TextStyle(fontSize: 18)),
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
                TextButton(
                  onPressed: () async{
                    wakeupTime = DateTime(wakeupTime.year, wakeupTime.month, wakeupTime.day, waketime.hour, waketime.minute);
                    calc.desiredWakeUpTime = wakeupTime;
                    bedtimeHeader = calc.calculateSleepTime();
                    final demoTime = DateTime.now().add(const Duration(minutes: 1)); // For testing purposes, set the bedtime notification to trigger in 5 seconds

                    await notificationPresenter.scheduleBedtimeNotification(bedtimeHeader);// schedule bedtime notification based on the new sleep record 
                    setState((){});
                    Navigator.pop(context);
                },
                child: const Text('Calculate My Bedtime'),
              ),
            ],
          ),
        ),
        );
      },
    );
  });
  }

  String _getPeriod(int hour) => hour < 12 ? 'AM' : 'PM';


  @override
  Widget build(BuildContext context){
    

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: _selectedIndex == 0 ? Text(
          'Bedtime: ${_getPMTime(bedtimeHeader.hour)}:${bedtimeHeader.minute.toString().padLeft(2, '0')} ${_getPeriod(bedtimeHeader.hour)}',
          style: TextStyle(
          fontSize: 30.0, 
          fontWeight: FontWeight.bold,)
        ) : Text(
          "Sleepy Scrum Boys",
          style: TextStyle(
            fontSize: 30.0,
            fontWeight: FontWeight.bold,
          )
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.home),
            onPressed:() => _onItemTapped(0),
          ) 
        ],
        automaticallyImplyLeading: false,
    ),
    body: IndexedStack(
      index: _selectedIndex,
      children: [
        _buildHomeScreen(),
        CalendarScreen(),
        DailyView(),
        ScreenTimeView(),
        LeaderboardView(),
        BadgeView(),
      ]
    )
    );
  }
  
  //logic to build the homescreen so that screen navigation can happen within an indexed stack
  Widget _buildHomeScreen(){
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: ListView(
        children: [
          
          //This is where relevant data will appear
          //Graph
          _buildControls(),
          const SizedBox(height: 5),
          _buildSleepChart(),
          const SizedBox(height: 5),
          Divider(color: Theme.of(context).dividerColor, indent: 8, endIndent: 8,),
          SizedBox(height: 5),
          ElevatedButton.icon(
            onPressed: () => _AddSleepRecord(),
            icon: Icon(Icons.add, color: Theme.of(context).colorScheme.onPrimary, size: 20),
            label: Text('Add a Sleep Record', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontSize: 20)), 
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          ),
          ElevatedButton.icon(
            onPressed: () => showTimeCalculator(),
            icon: Icon(Icons.bed, color: Theme.of(context).colorScheme.onPrimary, size: 20),
            label: Text('Find your Bedtime', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontSize: 20)), 
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          ),
          SizedBox(height: 5),
          Divider(color: Theme.of(context).dividerColor, indent: 8, endIndent: 8,),
          SizedBox(height: 5),
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                FloatingActionButton(
                heroTag: 'calendar',
                onPressed: () => _onItemTapped(1),
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Icon(Icons.calendar_month),
                ),
                Text("Calendar\n"),
              ]),
              SizedBox(width: 20),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                FloatingActionButton(
                heroTag: 'daily_home',
                onPressed: () => _onItemTapped(2),
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Icon(Icons.today)
              ),
                Text("Daily\nEntries", textAlign: TextAlign.center,)
              ]),
              SizedBox(width: 20),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                FloatingActionButton(
                heroTag: "screen_time",
                onPressed: () => _onItemTapped(3),
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Icon(Icons.schedule)
              ),
                Text("Screen\nTime", textAlign: TextAlign.center)
              ]),
              SizedBox(width: 20),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                FloatingActionButton(
                heroTag: "leaderboard",
                onPressed: () => _onItemTapped(4),
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Icon(Icons.leaderboard)
              ),
                Text("Rank\n", textAlign: TextAlign.center)
              ]),
              SizedBox(width: 20),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                FloatingActionButton(
                heroTag: "badges",
                onPressed: () => _onItemTapped(5),
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Icon(Icons.badge)
                ),
                Text("Badges\n", textAlign: TextAlign.center)
              ]),
          ],),
        ],
      ),
    );
  }

}