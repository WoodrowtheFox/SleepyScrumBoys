import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import '../presenter/sleepRecord_presenter.dart';
import '../model/sleepRecord.dart' as sleep_model;
import '../presenter/daily_presenter.dart';
import '../model/daily_model.dart' as daily_model;
import 'package:flutter_dropdown_alert/alert_controller.dart';
import 'package:flutter_dropdown_alert/model/data_alert.dart';
import '../presenter/level_presenter.dart';


class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final GlobalKey<MonthViewState> _monthViewKey = GlobalKey<MonthViewState>();
  final LevelPresenter levelPresenter = LevelPresenter();
  late EventController _controller;
  final delete = TextEditingController();
  sleep_model.SleepRecord? delete_index;

  TimeOfDay waketime = TimeOfDay.now();
  TimeOfDay sleeptime = TimeOfDay.now();

  String _getWeekDayName (int day) {
    return ["M","TU","W","TH","F","SAT","SUN"] [day];
  }

  String _getMonthName (int month) {
    return ["January","February","March","April","May",'June',"July","August","September","October","November","December"] [month];
  }
  @override
  void initState() {
    super.initState();
    _controller = EventController();
    _addRecords();
    _refreshRecords();
    _addDailies();
    _refreshDailies();
  }

  void _refreshRecords() {
    _controller.removeWhere((_) => true);
    _addRecords();
    setState(() {});
  }

  void _refreshDailies() {
    _controller.removeWhere((_) => true);
    _addDailies();
    setState(() {});
  }

  void _addRecords() {
    for (int i = 0; i < recordPresenter.records.length; i++) {
      final record = recordPresenter.getRecord(i);
      final BedTime = record?.BedTime;
      final wakeupTime = record?.wakeupTime;
      final sleepQuality = record?.sleepQuality;
      final hadDream = record?.hadDream;
      final wasNightmare = record?.wasNightmare;
      final dreamDescription = record?.dreamDescription;
      final wakeupFeeling = record?.wakeupFeeling;

      if (wakeupTime == null) continue;

      _controller.add(
        CalendarEventData(
          title: "Sleep Record",
          description:
              "Bedtime: ${BedTime?.hour}:${BedTime?.minute}\nWakeup Time: ${wakeupTime.hour}:${wakeupTime.minute}\n"
              "Sleep Quality: $sleepQuality\nDream Status: $hadDream\n"
              "Nightmare Status: $wasNightmare\nDream Description: $dreamDescription\n"
              "Wakeup Feeling: $wakeupFeeling",
          date: DateTime(wakeupTime.year, wakeupTime.month, wakeupTime.day),
          startTime: wakeupTime,
          endTime: wakeupTime.add(const Duration(hours: 1)),
          color: Theme.of(context).colorScheme.primary,
        ),
      );
    }
  }

void _addDailies() {
  for (int i = 0; i < daily_presenter.dailies.length; i++) {
    final daily = daily_presenter.getDaily(i);
    final date = daily?.date;
    if (date == null) continue;
    _controller.add(
        CalendarEventData(
          title: "Daily Summary",
          description: "Summary for ${date.month}/${date.day}/${date.year}",
          date: DateTime(date.year, date.month, date.day),
          startTime: DateTime(date.year, date.month, date.day, 0, 0),
          endTime: DateTime(date.year, date.month, date.day, 23, 59),
          color: Theme.of(context).colorScheme.secondary,
        ),
      );
    }
  }


 void _deleteRecord() {
  sleep_model.SleepRecord? localDeleteIndex;

  showDialog(
    context: context,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Delete Sleep Record'),
            content: SizedBox(
              height: 160,
              width: 300,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Which entry should be deleted?",
                    style: TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  DropdownButton<sleep_model.SleepRecord>(
                    hint: const Text('Select a record to delete'),
                    isDense: true,
                    isExpanded: true,
                    value: localDeleteIndex,
                    onChanged: (value) {
                      setDialogState(() {
                        localDeleteIndex = value;
                      });
                    },
                    items: recordPresenter.records
                        .map(
                          (record) => DropdownMenuItem<sleep_model.SleepRecord>(
                            value: record,
                            child: Text(record.wakeupTime.toString()),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: localDeleteIndex == null
                    ? null
                    : () async {
                        final toDelete = localDeleteIndex!;
                        await recordPresenter.deleteentry(toDelete);
                        setState(() {
                          recordPresenter.records.remove(toDelete);
                        });
                        _refreshRecords();
                        Navigator.pop(context);
                      },
                child: const Text(
                  'Delete Entry',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Calendar"),
        actions: [
          IconButton(
          icon: const Icon(
            Icons.delete
          ),
          onPressed: () => _deleteRecord(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshRecords,
          ),
          IconButton(
            icon: const Icon(Icons.today),
            onPressed: () {
              _monthViewKey.currentState?.jumpToMonth(DateTime.now());
            },
          ),
        ],
      ),
      body: MonthView(
        key: _monthViewKey,
        controller: _controller,
        monthViewStyle: MonthViewStyle(
          borderColor: Theme.of(context).colorScheme.onSecondary,
          minMonth: DateTime(2020),
          maxMonth: DateTime(2030),
          initialMonth: DateTime.now(),
          cellAspectRatio: 0.55,
          startDay: WeekDays.monday,
        ),
        monthViewBuilders: MonthViewBuilders(
          cellBuilder: (DateTime date, List<CalendarEventData> events, bool isToday, bool isInMonth, bool hideDaysNotInMonth) {
          return Container(
            decoration: BoxDecoration(
            color: isInMonth 
              ? Theme.of(context).colorScheme.surface 
              : Theme.of(context).colorScheme.secondary,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date.day.toString(),
                style: isInMonth
                  ? TextStyle(
                      color: isToday 
                        ? Theme.of(context).colorScheme.primary 
                        : Theme.of(context).textTheme.bodyMedium?.color,
                      fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                    )
                  : TextStyle(color: Theme.of(context).colorScheme.onSecondary),
              ),
              ...events.map(
                 (event) => GestureDetector(
                  onTap: () {
                    _showEventDetails(context, event);
                  },
                  child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                  decoration: BoxDecoration(
                    color: event.color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    event.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      overflow: TextOverflow.ellipsis,
                    ),
                  maxLines: 1,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
          weekDayBuilder: (int day) {
            return Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border.all(color: Theme.of(context).colorScheme.onSecondary)
              ),
              child: Text(
                _getWeekDayName(day),
                style: TextStyle(color: Colors.grey)
              ),
            );
          },
          headerStringBuilder: (DateTime date, {DateTime? secondaryDate}) {
            return "${_getMonthName(date.month - 1)} - ${date.year}";
          },
          onCellTap: (List<CalendarEventData> events, DateTime date) {
            _showDayEvents(context, events, date);
          },
          onDateLongPress: (DateTime date) {
            _AddSleepRecord();
          },
        ),
        monthViewThemeSettings: MonthViewThemeSettings(
          headerStyle: HeaderStyle(
            headerTextStyle: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color, fontWeight: FontWeight.bold),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
            )
            )
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'calender-non-home',
        onPressed: () => _AddSleepRecord(),
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: Icon(Icons.add),
      ),
    );
  }

  void _showDayEvents(
    BuildContext context,
    List<CalendarEventData> events,
    DateTime date,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${date.month}/${date.day}/${date.year}",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (events.isEmpty)
              const Text("No records or diaries for this day.")
            else
              ...events.map(
                (e) => GestureDetector(
                  onTap: () {
                   _showEventDetails(context, e);
                  },
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: e.color),
                    title: Text(e.title),
                  ), 
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showEventDetails(BuildContext context, CalendarEventData event) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(event.title),
        content: Text(
          event.description?.isNotEmpty == true
              ? event.description!
              : "No description provided.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

final RecordPresenter  recordPresenter = RecordPresenter();
final DailyPresenter daily_presenter = DailyPresenter();
final dream = TextEditingController();
final time = TextEditingController();

  List<int> rating = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];

  List<bool> boolvals = [false, true];
  DateTime BedTime = DateTime.now().subtract(const Duration(hours: 8));
  DateTime sleepTime = DateTime.now();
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
              child: const Text('click to Change Time'),
              ),
              Text("When did you go to sleep?", style: TextStyle(fontSize: 18)),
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
                  sleepTime = DateTime(sleepTime.year, sleepTime.month, sleepTime.day - 1, sleepTime.hour, sleepTime.minute);
                  await recordPresenter.addRecord(BedTime, sleepTime, wakeupTime, sleepQuality ?? 5, hadDream?? false, wasNightmare ?? false, dreamDescription ?? '', wakeupFeeling ?? 5);
                  await levelPresenter.updatelevel(250);
                  AlertController.show("Points Notification", "You got 250 points!", TypeAlert.success);
                  setState((){});
                  _refreshRecords();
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
}