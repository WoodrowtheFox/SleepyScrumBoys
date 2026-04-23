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
            ElevatedButton.icon(
              onPressed: () => dailyPresenter.navigateToCaffeine(context),
              icon: Icon(Icons.coffee, color: Theme.of(context).colorScheme.onPrimary, size: 20),
              label: Text('Add Caffeine Entry', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontSize: 20)), 
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => dailyPresenter.navigateToStress(context),
              icon: Icon(Icons.emoji_emotions, color: Theme.of(context).colorScheme.onPrimary, size: 20),
              label: Text('Add Stress Entry', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontSize: 20)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => dailyPresenter.navigateToNutrition(context),
              icon: Icon(Icons.restaurant, color: Theme.of(context).colorScheme.onPrimary, size: 20),
              label: Text('Add Nutrition Entry', style: TextStyle(color: Theme.of(context).colorScheme.onPrimary, fontSize: 20)),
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
