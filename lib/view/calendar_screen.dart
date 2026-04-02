import 'package:calendar_view/calendar_view.dart';
import 'package:flutter/material.dart';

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
    _addSampleEvents();
  }

  void _addSampleEvents() {
    final now = DateTime.now();
    _controller.addAll([
      CalendarEventData(
        title: "Team Standup",
        date: now,
        startTime: DateTime(now.year, now.month, now.day, 9, 0),
        endTime: DateTime(now.year, now.month, now.day, 9, 30),
        color: Colors.blue,
      ),
      CalendarEventData(
        title: "Design Review",
        date: now.add(const Duration(days: 2)),
        color: Colors.purple,
      ),
    ]);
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
        // ✅ v2.x.x: layout/date config goes into MonthViewStyle
        monthViewStyle: MonthViewStyle(
          minMonth: DateTime(2020),
          maxMonth: DateTime(2030),
          initialMonth: DateTime.now(),
          cellAspectRatio: 0.55,
          startDay: WeekDays.monday,
        ),
        // ✅ v2.x.x: all callbacks go into MonthViewBuilders
        monthViewBuilders: MonthViewBuilders(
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
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddEventDialog(context, DateTime.now()),
        child: const Icon(Icons.add),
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
              "${date.day}/${date.month}/${date.year}",
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (events.isEmpty)
              const Text("No events for this day.")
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