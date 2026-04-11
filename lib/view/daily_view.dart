import 'package:flutter_application_1/presenter/nutritionPresenter.dart';

import '../model/daily_model.dart';
import '../presenter/daily_presenter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../presenter/level_presenter.dart';
import 'package:time_picker_spinner/time_picker_spinner.dart';

class DailyView extends StatefulWidget{
  const DailyView({super.key});

  @override
  State<DailyView> createState() => DailyList();
}

final DailyPresenter dailyPresenter = DailyPresenter();
final NutritionRecordPresenter nutritionRecordPresenter = NutritionRecordPresenter();
final LevelPresenter levelPresenter = LevelPresenter();

class DailyList extends State<DailyView> {
  
  bool _isLoading = true;

  final meal_name = TextEditingController();
  final caffiene_amount_cont = TextEditingController();
  final caffiene_last = TextEditingController();
  final time = TextEditingController();
  final delete = TextEditingController();

  String? mealtemp;
  DailyModel? delete_index;
  TimeOfDay last_caffiene = TimeOfDay.now();

  DateTime date = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
  int? total_nap_time;
  Map<String, DateTime> meals =  Map();
  int? caffeine_amount;
  DateTime? caffeine_last_consumed;
  double? stresslevel;

  double? satietyScale; //how filling the meal was on a scale of 1-10
  double? qualityScale; //quality of nutrition on a scale of 1-10
  bool? wasHighFat; //whether the meal was high in fat or not
  bool? wasHighSugar; //whether the meal was high in sugar or not
  bool? wasHighProtein; //whether the meal was high in protein or not

  List<bool> was = [true, false];
  List<int> naptimes = [0, 1, 2, 3, 4, 5, 6, 7, 8];
  List<int> qualityrate = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];
  List<double> levels = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0];


  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().firstWhere((user) => user != null);
    loadDailies();
  }

  Future<void> loadDailies() async {
    try {
      await dailyPresenter.loadDaily();
      await nutritionRecordPresenter.loadnutritionrecords();
    } catch (e) {
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _AddDailyEntry() {
    showDialog(
      context: context, 
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Enter your inital Daily Entry'),
          content: SizedBox(
            height: 500,
            width: 100,
            child: ListView(
            children: <Widget>[
              Text("How long was your nap(round to the nearest hour)?", style: TextStyle(fontSize: 18)),
              SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<int>(
                hint: const Text(
                  'Please select from 1-8',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: total_nap_time,
                  onChanged: (value){
                    setDialogState(() {
                      total_nap_time = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<int>(
                      value: -1,
                      child: Text('Please select from 0-10'),
                    ),
                    ...naptimes.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
            TextField(
                controller: meal_name,
                autofocus:  true,
                decoration: 
                const InputDecoration(
                  hintText: 'What did you eat?',
                  contentPadding: EdgeInsets.symmetric(vertical: 25.0, horizontal: 10.0),
                ),
                onChanged: (value){
                mealtemp = value;
                }
              ),
            Text("How filling was the meal?", style: TextStyle(fontSize: 18)),
              SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<double>(
                hint: const Text(
                  'Please select from 1-10',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: satietyScale,
                  onChanged: (value){
                    setDialogState(() {
                      satietyScale = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<double>(
                      value: 0,
                      child: Text('Please select from 1-10'),
                    ),
                    ...levels.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),  
            Text("How was the quality of the meal?", style: TextStyle(fontSize: 18)),
              SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<double>(
                hint: const Text(
                  'Please select from 1-10',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: qualityScale,
                  onChanged: (value){
                    setDialogState(() {
                      qualityScale = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<double>(
                      value: 0,
                      child: Text('Please select from 1-10'),
                    ),
                    ...levels.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
            Text("Was it a high fat meal?", style: TextStyle(fontSize: 18)),
                SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<bool>(
                hint: const Text(
                  'Please select true or false',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: wasHighFat,
                  onChanged: (value){
                    setDialogState(() {
                      wasHighFat = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<bool>(
                      value: null,
                      child: Text('Please select true or false'),
                    ),
                    ...was.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
            Text("Was it a high protein meal?", style: TextStyle(fontSize: 18)),
                SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<bool>(
                hint: const Text(
                  'Please select true or false',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: wasHighProtein,
                  onChanged: (value){
                    setDialogState(() {
                      wasHighProtein = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<bool>(
                      value: null,
                      child: Text('Please select true or false'),
                    ),
                    ...was.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
            Text("Was it a high sugar?", style: TextStyle(fontSize: 18)),
                SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<bool>(
                hint: const Text(
                  'Please select true or false',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: wasHighSugar,
                  onChanged: (value){
                    setDialogState(() {
                      wasHighSugar = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<bool>(
                      value: null,
                      child: Text('Please select true or false'),
                    ),
                    ...was.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
            Text("What is your average stress today?", style: TextStyle(fontSize: 18)),
            SizedBox(
                height: 30,
                width: 75,
                child : DropdownButton<double>(
                hint: const Text(
                  'How stressed have you been?',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: stresslevel,
                  onChanged: (value){
                    setDialogState(() {
                      stresslevel = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<double>(
                      value: 0,
                      child: Text('Please select from 1-10'),
                    ),
                    ...levels.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
            TextField(
                controller: caffiene_amount_cont,
                autofocus:  true,
                decoration: 
                const InputDecoration(
                  hintText: 'How much caffiene did you have?',
                  contentPadding: EdgeInsets.symmetric(vertical: 25.0, horizontal: 10.0),
                ),
                onChanged: (value){
                caffeine_amount = int.tryParse(value);
                }
              ),
            Text("When did you last have caffiene?", style: TextStyle(fontSize: 18)),
              Text("Selected Time: ${last_caffiene.hour}:${last_caffiene.minute}", style: TextStyle(fontSize: 18)),
              TextButton(
              onPressed: () async {
                final TimeOfDay? timeOfDay = await showTimePicker(
                    context: context, 
                    initialTime: last_caffiene,
                    initialEntryMode: TimePickerEntryMode.dial,);
                  if(timeOfDay != null){
                    setDialogState(() {last_caffiene = timeOfDay;});}
              },
              child: const Text('Enter Time'),
              ),
            TextButton(
              onPressed: () async{
                  caffeine_last_consumed = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, last_caffiene.hour, last_caffiene.minute);
                  meals[mealtemp ?? 'None'] = DateTime.now();
                  await dailyPresenter.addDaily(date, total_nap_time ?? 0, meals, qualityScale ?? 0.0, caffeine_amount ?? 0, caffeine_last_consumed ?? date, stresslevel ?? 0.0);
                  await nutritionRecordPresenter.addNutritionRecord(satietyScale ?? 0.0, qualityScale ?? 0.0, date, wasHighFat ?? false, wasHighSugar ?? false, wasHighProtein ?? false);
                  //For adding to the users level points
                  await levelPresenter.updatelevel(50);
                  setState((){});
                  Navigator.pop(context);
              },
              child: const Text('Add Daily Entry'),
            ),
            ],
          ),
        ),
        );
      }
    );
  });
  }

  void _delete(){
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Delete Daily Entry'),
          content: SizedBox(
            height: 200,
            width: 100, 
            child: ListView(
            children: <Widget>[
              Text("Which entry should be deleted?", style: TextStyle(fontSize: 18)),
              SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<DailyModel>(
                hint: const Text(
                  'Please select one to delete',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: delete_index,
                  onChanged: (value){
                    setDialogState(() {
                      delete_index = value;
                    });
                  },
                  items: [
                      DropdownMenuItem<DailyModel>(
                      value: DailyModel(date: date, total_nap_time: 0, quality: [0], caffeine_amount: 0, caffeine_last_consumed: caffeine_last_consumed, meals: meals, stressLevel: stresslevel),
                      child: Text('Please select one to delete'),
                    ),
                    ...dailyPresenter.dailys.map(
                      (Daily) => DropdownMenuItem(value: Daily, child: Text(Daily.date.toString())),
                    ),
                  ],
                ),),
              TextButton(
              onPressed: () async{
                  await dailyPresenter.deleteDaily(delete_index ?? DailyModel(date: date, total_nap_time: 0, quality: [0], caffeine_amount: 0, caffeine_last_consumed: caffeine_last_consumed, meals: meals, stressLevel: 0.0));
                  //For added to a users level
                  await levelPresenter.updatelevel(-50);
                  setState((){dailyPresenter.dailys.remove(delete_index);});
                  delete_index = null;
                  Navigator.pop(context);
              },
              child: const Text('Delete Entry'),
        ),
        ])));
      });
    });
  }

  void _editDaily(){
    showDialog(
      context: context, 
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Update the current day'),
          content: SizedBox(
            height: 500,
            width: 100,
            child: ListView(
            children: <Widget>[
              Text("How long was your next nap(round to the nearest hour)?", style: TextStyle(fontSize: 18)),
              SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<int>(
                hint: const Text(
                  'Please select from 1-8',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: total_nap_time,
                  onChanged: (value){
                    setDialogState(() {
                      total_nap_time = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<int>(
                      value: -1,
                      child: Text('Please select from 0-10'),
                    ),
                    ...naptimes.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
            TextField(
                controller: meal_name,
                autofocus:  true,
                decoration: 
                const InputDecoration(
                  hintText: 'What did you eat? If no new meals enter "none"',
                  contentPadding: EdgeInsets.symmetric(vertical: 25.0, horizontal: 10.0),
                ),
                onChanged: (value){
                  mealtemp = value;
                }
              ),
            Text("How filling was the meal?", style: TextStyle(fontSize: 18)),
              SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<double>(
                hint: const Text(
                  'Please select from 1-10',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: satietyScale,
                  onChanged: (value){
                    setDialogState(() {
                      satietyScale = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<double>(
                      value: 0,
                      child: Text('Please select from 1-10'),
                    ),
                    ...levels.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
            Text("How was the quality of the meal?(if no new meal dont enter anything)", style: TextStyle(fontSize: 18)),
              SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<double>(
                hint: const Text(
                  'Please select from 1-10',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: qualityScale,
                  onChanged: (value){
                    setDialogState(() {
                      qualityScale = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<double>(
                      value: -1,
                      child: Text('Please select from 1-10'),
                    ),
                    ...levels.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
            Text("Was it a high fat meal?", style: TextStyle(fontSize: 18)),
                SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<bool>(
                hint: const Text(
                  'Please select true or false',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: wasHighFat,
                  onChanged: (value){
                    setDialogState(() {
                      wasHighFat = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<bool>(
                      value: null,
                      child: Text('Please select true or false'),
                    ),
                    ...was.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
            Text("Was it a high protein meal?", style: TextStyle(fontSize: 18)),
                SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<bool>(
                hint: const Text(
                  'Please select true or false',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: wasHighProtein,
                  onChanged: (value){
                    setDialogState(() {
                      wasHighProtein = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<bool>(
                      value: null,
                      child: Text('Please select true or false'),
                    ),
                    ...was.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
            Text("Was it a high sugar?", style: TextStyle(fontSize: 18)),
                SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<bool>(
                hint: const Text(
                  'Please select true or false',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: wasHighSugar,
                  onChanged: (value){
                    setDialogState(() {
                      wasHighSugar = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<bool>(
                      value: null,
                      child: Text('Please select true or false'),
                    ),
                    ...was.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
            Text("What is your average stress today?", style: TextStyle(fontSize: 18)),
            SizedBox(
                height: 30,
                width: 75,
                child : DropdownButton<double>(
                hint: const Text(
                  'How stressed have you been?',
                  ),
                  isDense: true,
                  isExpanded: true,
                  value: stresslevel,
                  onChanged: (value){
                    setDialogState(() {
                      stresslevel = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<double>(
                      value: 0,
                      child: Text('Please select from 1-10'),
                    ),
                    ...levels.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
            TextField(
                controller: caffiene_amount_cont,
                autofocus:  true,
                decoration: 
                const InputDecoration(
                  hintText: 'How much more caffiene did you have?',
                  contentPadding: EdgeInsets.symmetric(vertical: 25.0, horizontal: 10.0),
                ),
                onChanged: (value){
                caffeine_amount = int.tryParse(value);
                }
              ),
            Text("When did you last have caffiene?", style: TextStyle(fontSize: 18)),
              Text("Selected Time: ${last_caffiene.hour}:${last_caffiene.minute}", style: TextStyle(fontSize: 18)),
              TextButton(
              onPressed: () async {
                final TimeOfDay? timeOfDay = await showTimePicker(
                    context: context, 
                    initialTime: last_caffiene,
                    initialEntryMode: TimePickerEntryMode.dial,);
                  if(timeOfDay != null){
                    setDialogState(() {last_caffiene = timeOfDay;});}
              },
              child: const Text('Enter Time'),
              ),
            TextButton(
              onPressed: () async{
                  caffeine_last_consumed = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day, last_caffiene.hour, last_caffiene.minute);
                  await dailyPresenter.updateDaily(date, total_nap_time ?? 0, mealtemp ?? 'None', DateTime.now(), qualityScale ?? 0.0, caffeine_amount ?? 0, caffeine_last_consumed ?? date, stresslevel ?? 0.0);
                  await nutritionRecordPresenter.addNutritionRecord(satietyScale ?? 0.0, qualityScale ?? 0.0, date, wasHighFat ?? false, wasHighSugar ?? false, wasHighProtein ?? false);
                  //For adding to the users level points
                  await levelPresenter.updatelevel(150);
                  setState((){loadDailies();});
                  Navigator.pop(context);
              },
              child: const Text('Update Daily Entry'),
            ),
            ],
          ),
        ),
        );
      }
    );
  });
  }

  @override
  Widget build(BuildContext context){
    final dailys = dailyPresenter.dailys;

    return Scaffold(
      appBar: AppBar(title: const Text('Daily Entries'),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.add
          ),
          onPressed: () => _AddDailyEntry(),
          ),
        IconButton(
          icon: const Icon(
            Icons.edit
          ),
          onPressed: () => _editDaily(),
          ),
        IconButton(
          icon: const Icon(
            Icons.delete
          ),
          onPressed: () => _delete(),
          ),
        IconButton(
          icon: const Icon(
            Icons.search
          ),
          onPressed: () {
            showSearch( 
              context: context,
              delegate: forsearch(),
              );
            },
          ),
          ],
        ),
      body: 
        _isLoading
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
        itemCount: dailys.length,
        itemBuilder: (context, index){
          final daily = dailys[index];
          return ListTile(
            title: Text(daily.date.toString()),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Nap Time: ' + daily.total_nap_time.toString()),
                Text('Meals: ' + daily.meals.toString()),
                Text('Quality of Meals: ' + daily.quality.toString()),
                Text('Caffiene Total: ' + daily.caffeine_amount.toString()),
                Text('Last Had Caffiene: ' + daily.caffeine_last_consumed.toString()),
                Text('Your average amount of stress: ' + daily.stressLevel.toString()),
              ],
            ),
          );
        },
      ),
    );
  }
}
class forsearch extends SearchDelegate {

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        onPressed: () {
          query = '';
        },
        icon: Icon(Icons.clear),
      ),
    ];
  }
  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      onPressed: () {
        close(context, null);
      },
      icon: Icon(Icons.arrow_back),
    );
  }
  @override
  Widget buildResults(BuildContext context) {
    List<String> dailylist = [];
    for (var DailyModel in dailyPresenter.dailys) {
      if (DailyModel.date.toString().toLowerCase().contains(query.toLowerCase())) {
        dailylist.add(DailyModel.date.toString());
      }
    }
     return ListView.builder(
      itemCount: dailylist.length,
      itemBuilder: (context, index) {
        var result = dailylist[index];
        return ListTile(title: Text(result));
      },
    );
  }
  @override
  Widget buildSuggestions(BuildContext context) {
    List<String> dailylist = [];
    for (var DailyModel in dailyPresenter.dailys) {
      if (DailyModel.date.toString().toLowerCase().contains(query.toLowerCase())) {
        dailylist.add(DailyModel.date.toString());
      }
    }
     return ListView.builder(
      itemCount: dailylist.length,
      itemBuilder: (context, index) {
        var result = dailylist[index];
        return ListTile(title: Text(result));
      },
    );
  }
}