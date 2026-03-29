import 'package:flutter/material.dart';
import '../model/sleepRecord.dart';
import '../presenter/sleepRecord_presenter.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SleepRecordView extends StatefulWidget{
  const SleepRecordView({super.key}); 

  @override
  State<SleepRecordView> createState() => RecordLists();
}

final RecordPresenter recordPresenter = RecordPresenter();

class RecordLists extends State<SleepRecordView> {
  bool _isLoading = true;

  final dream = TextEditingController();
  final time = TextEditingController();

  final delete = TextEditingController();

  Record? delete_index;
  DateTime wakeupTime = DateTime.now(); 
  int? sleepQuality; 
  bool? hadDream; 
  bool? wasNightmare; 
  String? dreamDescription; 
  int? wakeupFeeling;

  List<int> rating = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10];

  List<bool> boolvals = [false, true];

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().firstWhere((user) => user != null);
    loadRecords();
  }

  Future<void> loadRecords() async {
    try {
    await recordPresenter.loadRecords();
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
  }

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
              Text("Enter time you woke up at, \nUse 24hr clock \n(yyyy-MM-dd HH:mm)", style: TextStyle(fontSize: 18, color: Colors.black)),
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
  void _delete(){
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Delete Stress Record'),
          content: SizedBox(
            height: 200,
            width: 100, 
            child: ListView(
            children: <Widget>[
              Text("Which entry should be deleted?", style: TextStyle(fontSize: 18, color: Colors.black)),
              SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<Record>(
                hint: const Text(
                  'Please select one to delete',
                  style: TextStyle(color: Colors.black),
                  ),
                  dropdownColor: Colors.blue[100],
                  isDense: true,
                  isExpanded: true,
                  value: delete_index,
                  onChanged: (value){
                    setDialogState(() {
                      delete_index = value;
                    });
                  },
                  items: [
                      DropdownMenuItem<Record>(
                      value: Record(wakeupTime: DateTime.now(), sleepQuality: 0, dreamDescription: '', wakeupFeeling: 0),
                      child: Text('Please select one to delete'),
                    ),
                    ...recordPresenter.records.map(
                      (Record) => DropdownMenuItem(value: Record, child: Text(Record.wakeupTime.toString())),
                    ),
                  ],
                ),),
              TextButton(
              onPressed: () async{
                  await recordPresenter.deleteentry(delete_index ?? Record(wakeupTime: DateTime.now(), sleepQuality: 0, dreamDescription: '', wakeupFeeling: 0));
                  setState((){recordPresenter.records.remove(delete_index);});
                  Navigator.pop(context);
              },
              child: const Text('Delete Entry'),
        ),
        ])));
      });
    });
  }

  @override
  Widget build(BuildContext context){
    final records = recordPresenter.records;

    return Scaffold(
      appBar: AppBar(title: const Text('Sleep Records'),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.add
          ),
          onPressed: () => _AddSleepRecord(),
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
        itemCount: records.length,
        itemBuilder: (context, index){
          final record = records[index];
          return ListTile(
            title: Text(record.wakeupTime.toString()),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Sleep Quality: ${record.sleepQuality}'),
                Text('Had Dream?: ${record.hadDream}'),
                Text('Was Nightmare?: ${record.wasNightmare}'),
                Text('Dream Description: ${record.dreamDescription}'),
                Text('Woke up Feeling: ${record.wakeupFeeling}'),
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
    List<String> recordlist = [];
    for (var Record in recordPresenter.records) {
      if (Record.wakeupTime.toString().toLowerCase().contains(query.toLowerCase())) {
        recordlist.add(Record.wakeupTime.toString());
      }
    }
     return ListView.builder(
      itemCount: recordlist.length,
      itemBuilder: (context, index) {
        var result = recordlist[index];
        return ListTile(title: Text(result));
      },
    );
  }
  @override
  Widget buildSuggestions(BuildContext context) {
    List<String> recordlist = [];
    for (var Record in recordPresenter.records) {
      if (Record.wakeupTime.toString().toLowerCase().contains(query.toLowerCase())) {
        recordlist.add(Record.wakeupTime.toString());
      }
    }
     return ListView.builder(
      itemCount: recordlist.length,
      itemBuilder: (context, index) {
        var result = recordlist[index];
        return ListTile(title: Text(result));
      },
    );
  }
}