import 'package:flutter/material.dart';
import 'package:flutter_application_1/presenter/level_presenter.dart';
import '../model/sleepRecord.dart';
import '../presenter/sleepRecord_presenter.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SleepRecordView extends StatefulWidget{
  const SleepRecordView({super.key}); 

  @override
  State<SleepRecordView> createState() => RecordLists();
}

final RecordPresenter recordPresenter = RecordPresenter();
final LevelPresenter levelPresenter = LevelPresenter();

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
                  //For added to a users level
                  await levelPresenter.updatelevel(-200);
                  setState((){recordPresenter.records.remove(delete_index);});
                  delete_index = null;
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