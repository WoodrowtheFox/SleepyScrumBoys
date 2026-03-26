import 'dart:ffi';

import 'package:flutter/material.dart';
import '../presenter/sleepRecord_presenter.dart';
class HomeScreen extends StatefulWidget{
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => MainScreen();
}

class MainScreen extends State<HomeScreen>{
  final RecordPresenter  recordPresenter = RecordPresenter();

  final time = TextEditingController();
  final dream = TextEditingController();

  List<int> rating = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];

  List<bool> boolvals = [false, true];

  DateTime wakeupTime = DateTime.now();
  int? sleepQuality = 0; 
  bool? hadDream = false; 
  bool? wasNightmare = false; 
  String? dreamDescription = ''; 
  int? wakeupFeeling = 0;

  void _AddSleepRecord() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Enter your sleep record'),
          content: ListView(
            children: <Widget>[
              SizedBox(
                height: 40,
                width: 75,
                child: TextField(
                  controller: time,
                  autofocus:  true,
                  decoration: 
                  const InputDecoration(
                    hintText: 'Please Enter Time You Awoke At, \n Use 24hr clock (mm-dd-yyyy 00:00)',
                    contentPadding: EdgeInsets.symmetric(vertical: 25.0, horizontal: 10.0),
                  ),
                  onChanged: (value){
                  wakeupTime = DateTime.parse(value);
                  }
                ),
              ),
              SizedBox(
                height: 30,
                width: 75,
                child : DropdownButton<int>(
                hint: const Text(
                  'What was your Sleep Quality?',
                  style: TextStyle(color: Colors.white),
                  ),
                  dropdownColor: Colors.blue[100],
                  isDense: true,
                  isExpanded: true,
                  value: sleepQuality,
                  onChanged: (value){
                    setState(() {
                      sleepQuality = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<int>(
                      value: 5,
                      child: Text('Please select from 1-10'),
                    ),
                    ...rating.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
                SizedBox(
                height: 30,
                width: 75,
                child : DropdownButton<bool>(
                hint: const Text(
                  'Did you have a Dream?',
                  style: TextStyle(color: Colors.white),
                  ),
                  dropdownColor: Colors.blue[100],
                  isDense: true,
                  isExpanded: true,
                  value: hadDream,
                  onChanged: (value){
                    setState(() {
                      hadDream = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<bool>(
                      value: false,
                      child: Text('Please select either true or false'),
                    ),
                    ...boolvals.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
                SizedBox(
                height: 30,
                width: 75,
                child : DropdownButton<bool>(
                hint: const Text(
                  'If you had a dream, was it a nightmare?',
                  style: TextStyle(color: Colors.white),
                  ),
                  dropdownColor: Colors.blue[100],
                  isDense: true,
                  isExpanded: true,
                  value: wasNightmare,
                  onChanged: (value){
                    setState(() {
                      wasNightmare = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<bool>(
                      value: false,
                      child: Text('Please select either true or false'),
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
                  hintText: 'Please describe What your dream was like?',
                  contentPadding: EdgeInsets.symmetric(vertical: 25.0, horizontal: 10.0),
                ),
                onChanged: (value){
                dreamDescription = value;
                }
              ),
              SizedBox(
                height: 30,
                width: 75,
                child : DropdownButton<int>(
                hint: const Text(
                  'How did you feel waking up?',
                  style: TextStyle(color: Colors.white),
                  ),
                  dropdownColor: Colors.blue[100],
                  isDense: true,
                  isExpanded: true,
                  value: wakeupFeeling,
                  onChanged: (value){
                    setState(() {
                      wakeupFeeling = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<int>(
                      value: 5,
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
                  Navigator.pop(context);
              },
              child: const Text('Add Your Sleep Record'),
            ),
            ],
          ),
        );
        },
      );
    }

  @override
  Widget build(BuildContext context){

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Bedtime',
          style: TextStyle(
          fontSize: 24.0, 
          fontWeight: FontWeight.bold,)
        ),
        automaticallyImplyLeading: false,
    ),
    body: Padding(
      padding: const EdgeInsets.all(24.0),
      child: ListView(
        children: [
          ElevatedButton.icon(
            onPressed: () => _AddSleepRecord(),
            icon: const Icon(Icons.add),
            label: const Text('Add a Sleep Record'), 
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.purple,
            ),
          ),
        ],
      ),
    ),
    );
  }
}