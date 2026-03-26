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
          content: SizedBox(
            height: 500,
            width: 100, 
            child: ListView(
            children: <Widget>[
              Text("What was your Sleep Quality?", style: TextStyle(fontSize: 18, color: Colors.black)),
              SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<int>(
                hint: const Text(
                  'Please select from 1-10',
                  style: TextStyle(color: Colors.black),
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
                Text("Did you have a Dream?", style: TextStyle(fontSize: 18, color: Colors.black)),
                SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<bool>(
                hint: const Text(
                  'Please select true or false',
                  style: TextStyle(color: Colors.black),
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
                      value: null,
                      child: Text('Please select true or false'),
                    ),
                    ...boolvals.map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
                Text("If you did, was it a nightmare?", style: TextStyle(fontSize: 18, color: Colors.black)),
                SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<bool>(
                hint: const Text(
                  'Please select true or false',
                  style: TextStyle(color: Colors.black),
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
              Text("How did you feel waking up?", style: TextStyle(fontSize: 18, color: Colors.black)),
              SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<int>(
                hint: const Text(
                  'Please select from 1-10',
                  style: TextStyle(color: Colors.black),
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
        title: Text('Bedtime:',
          style: TextStyle(
          fontSize: 30.0, 
          fontWeight: FontWeight.bold,)
        ),
        automaticallyImplyLeading: false,
    ),
    body: Padding(
      padding: const EdgeInsets.all(24.0),
      child: ListView(
        children: [
          //This is where relevant data will appear
          SizedBox(height: 300),
          Divider(color: Colors.black, indent: 12, endIndent: 12,),
          SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: () => _AddSleepRecord(),
            icon: const Icon(Icons.add, color: Colors.black, size: 20),
            label: const Text('Add a Sleep Record', style: TextStyle(color: Colors.black, fontSize: 20)), 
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