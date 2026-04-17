import '../model/daily_model.dart';
import '../presenter/daily_presenter.dart';
import 'package:flutter/material.dart';
import 'caffeineView.dart';
import 'nutritionView.dart';
import 'stressView.dart';
import 'package:flutter_dropdown_alert/alert_controller.dart';
import 'package:flutter_dropdown_alert/model/data_alert.dart';

class DailyView extends StatefulWidget {
  const DailyView({super.key});

  @override
  State<DailyView> createState() => DailyList();
}

final DailyPresenter dailyPresenter = DailyPresenter();

class DailyList extends State<DailyView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daily')),
      body: Center(
        child: Wrap(
          spacing: 16,
          runSpacing: 16,
          alignment: WrapAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CaffeineEntryScreen())),
              child: const Text('Caffeine Entry'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const StressEntryScreen())),
              child: const Text('Stress Entry'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const NutritionEntryScreen())),
              child: const Text('Nutrition Entry'),
            ),
          ],
        ),
      ),
    );
  }
}
