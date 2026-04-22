import 'package:flutter/material.dart';
import '../presenter/stressPresenter.dart';
import 'package:flutter_dropdown_alert/alert_controller.dart';
import 'package:flutter_dropdown_alert/model/data_alert.dart';
import '../presenter/level_presenter.dart';
import '../presenter/daily_presenter.dart';
final LevelPresenter levelPresenter = LevelPresenter();
final DailyPresenter daily_presenter = DailyPresenter();

class StressEntryScreen extends StatefulWidget {
  const StressEntryScreen({super.key});

  @override
  State<StressEntryScreen> createState() => _StressEntryScreenState();
}

class _StressEntryScreenState extends State<StressEntryScreen> {
  final StressPresenter stressPresenter = StressPresenter();
  double? stresslevel;

  Future<void> _save() async {
    await levelPresenter.updatelevel(50);
    AlertController.show("Points Notification", "You got 50 points!", TypeAlert.success);
    final date = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    // Use updateDaily with minimal placeholders while only setting stresslevel
    await daily_presenter.updateDaily(date, 0, 'None', DateTime.now(), 0.0, 0.0, date, stresslevel ?? 0.0);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stress Entry')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            const Text('How stressed have you been today?', style: TextStyle(fontSize: 16)),
            Slider(
              min: 0,
              max: 10,
              divisions: 10,
              value: (stresslevel ?? 0.0),
              label: (stresslevel ?? 0.0).toString(),
              onChanged: (v) => setState(() => stresslevel = v),
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _save, child: const Text('Save'))
          ],
        ),
      ),
    );
  }
}
