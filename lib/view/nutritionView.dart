import 'package:flutter/material.dart';
import '../presenter/nutritionPresenter.dart';
import 'package:flutter_dropdown_alert/alert_controller.dart';
import 'package:flutter_dropdown_alert/model/data_alert.dart';
import '../presenter/level_presenter.dart';
final LevelPresenter levelPresenter = LevelPresenter();

class NutritionEntryScreen extends StatefulWidget {
  const NutritionEntryScreen({super.key});

  @override
  State<NutritionEntryScreen> createState() => _NutritionEntryScreenState();
}

class _NutritionEntryScreenState extends State<NutritionEntryScreen> {
  final NutritionRecordPresenter nutritionPresenter = NutritionRecordPresenter();

  double? satietyScale;
  double? qualityScale;
  bool? wasHighFat;
  bool? wasHighSugar;
  bool? wasHighProtein;
  final List<double> levels = [1,2,3,4,5,6,7,8,9,10].map((e)=>e.toDouble()).toList();

  Future<void> _save() async {
    await levelPresenter.updatelevel(50);
    AlertController.show("Points Notification", "You got 50 points!", TypeAlert.success);
    final date = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    await nutritionPresenter.addNutritionRecord(satietyScale ?? 0.0, qualityScale ?? 0.0, date, wasHighFat ?? false, wasHighSugar ?? false, wasHighProtein ?? false);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nutrition Entry')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: ListView(
          children: [
            const Text('How filling was the meal?', style: TextStyle(fontSize: 16)),
            DropdownButton<double>(
              isExpanded: true,
              value: satietyScale,
              hint: const Text('Select 1-10'),
              items: [
                ...levels.map((v) => DropdownMenuItem(value: v, child: Text(v.toString())))
              ],
              onChanged: (v) => setState(() => satietyScale = v),
            ),
            const SizedBox(height: 8),
            const Text('Rate general nutritional value: ', style: TextStyle(fontSize: 16)),
            DropdownButton<double>(
              isExpanded: true,
              value: qualityScale,
              hint: const Text('Select 1-10'),
              items: [
                ...levels.map((v) => DropdownMenuItem(value: v, child: Text(v.toString())))
              ],
              onChanged: (v) => setState(() => qualityScale = v),
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              title: const Text('High fat'),
              value: wasHighFat ?? false,
              onChanged: (v) => setState(() => wasHighFat = v),
            ),
            CheckboxListTile(
              title: const Text('High sugar'),
              value: wasHighSugar ?? false,
              onChanged: (v) => setState(() => wasHighSugar = v),
            ),
            CheckboxListTile(
              title: const Text('High protein'),
              value: wasHighProtein ?? false,
              onChanged: (v) => setState(() => wasHighProtein = v),
            ),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: _save, child: const Text('Save'))
          ],
        ),
      ),
    );
  }
}
