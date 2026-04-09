import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';
import '../presenter/sleepRecord_presenter.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  final GlobalKey<MonthViewState> _monthViewKey = GlobalKey<MonthViewState>();
  late EventController _controller;

  @override
  void initState() {
    super.initState();
    _controller = EventController();
    _addRecords();
  }

  void _refreshRecords() {
    _controller.removeWhere((_) => true);
    _addRecords();
    setState(() {});
  }

  void _addRecords() {
    final now = DateTime.now();
    
    for (int i = 0; i < recordPresenter.records.length; i++) {
      if (recordPresenter.getRecord(i)?.wakeupTime != null){
        _controller.add(
          CalendarEventData(
            title: "Title",
            date: DateTime(
              recordPresenter.getRecord(i)?.wakeupTime.year ?? DateTime.now().year,
              recordPresenter.getRecord(i)?.wakeupTime.month ?? DateTime.now().month,
              recordPresenter.getRecord(i)?.wakeupTime.day ?? DateTime.now().day,
            ),
            startTime: DateTime(
              recordPresenter.getRecord(i)?.wakeupTime.year ?? DateTime.now().year,
              recordPresenter.getRecord(i)?.wakeupTime.month ?? DateTime.now().month,
              recordPresenter.getRecord(i)?.wakeupTime.day ?? DateTime.now().day,
            ),
            endTime: DateTime(
              recordPresenter.getRecord(i)?.wakeupTime.year ?? DateTime.now().year,
              recordPresenter.getRecord(i)?.wakeupTime.month ?? DateTime.now().month,
              recordPresenter.getRecord(i)?.wakeupTime.day ?? DateTime.now().day,
            ),
            color: Theme.of(context).colorScheme.primary
          ),
      );
      }
    }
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
                color: isInMonth ? Theme.of(context).colorScheme.surface : Theme.of(context).colorScheme.secondary,
              ),
              child: Column(
                children: [Text(
                  date.day.toString(), 
                  style: isInMonth ? 
                    TextStyle(
                    color: isToday ? Theme.of(context).colorScheme.primary : Theme.of(context).textTheme.bodyMedium?.color,
                    fontWeight: isToday ? FontWeight.bold : FontWeight.normal
                    ) : 
                    TextStyle(
                      color: Theme.of(context).colorScheme.onSecondary
                    )
                  ),
                  ]
                )
            );
          },
          onCellTap: (List<CalendarEventData> events, DateTime date) {
            _showDayEvents(context, events, date);
          },
          onEventTap: (CalendarEventData event, DateTime date) {
            _showEventDetails(context, event);
          },
          onDateLongPress: (DateTime date) {
            _showAddEventDialog(context, date);
          },
        ),
        monthViewThemeSettings: MonthViewThemeSettings(
          weekDayBorderColor: Theme.of(context).colorScheme.onSecondary,
          weekDayBackgroundColor: Theme.of(context).colorScheme.secondary, 
          weekDayTextStyle: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
          headerStyle: HeaderStyle(
            headerTextStyle: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color, fontWeight: FontWeight.bold),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
            )
            )
        ),
      ),
      floatingActionButton: FloatingActionButton(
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
                (e) => ListTile(
                  leading: CircleAvatar(backgroundColor: e.color),
                  title: Text(e.title),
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
final dream = TextEditingController();
  final time = TextEditingController();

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
              Text("Enter time you woke up at, \nUse 24hr clock \n(yyyy-MM-dd HH:mm)", style: TextStyle(fontSize: 18)),
              TextField(
                  controller: time,
                  autofocus:  true,
                  decoration: 
                  const InputDecoration(
                    hintText: 'e.g. 2026-03-28 07:30',
                    contentPadding: EdgeInsets.symmetric(vertical: 20.0, horizontal: 10.0),
                  ),
                  onChanged: (value){
                    try {
                      wakeupTime = DateTime.parse(value);
                    } catch (e) {
                      // Ignore invalid/incomplete input while user is still typing
                    }
                  }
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
                  await recordPresenter.addRecord(wakeupTime, sleepQuality ?? 5, hadDream?? false, wasNightmare ?? false, dreamDescription ?? '', wakeupFeeling ?? 5);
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
  void _showAddEventDialog(BuildContext context, DateTime date) {
    final titleController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Add Event"),
        content: TextField(
          controller: titleController,
          decoration: const InputDecoration(hintText: "Event title"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (titleController.text.isNotEmpty) {
                _controller.add(
                  CalendarEventData(
                    title: titleController.text,
                    date: date,
                    color: Colors.teal,
                  ),
                );
                Navigator.pop(context);
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }
}