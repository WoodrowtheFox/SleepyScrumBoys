import 'package:flutter/material.dart';
import 'package:flutter_application_1/model/stressEntryModel.dart';
import '../presenter/StressEntryPresenter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../presenter/level_presenter.dart';

class StressEntryView extends StatefulWidget{
  const StressEntryView({super.key});

  @override
  State<StressEntryView> createState() => _Entries();
}

final StressEntryPresenter stressEntryPresenter = StressEntryPresenter();
final LevelPresenter levelPresenter = LevelPresenter();

class _Entries extends State<StressEntryView> {
  bool _isLoading = true;
  final time = TextEditingController();

  StressEntry? delete_index;
  DateTime date = DateTime.now();
  double? stresslevel;

  List<double> levels = [1.0, 2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0];

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().firstWhere((user) => user != null); 
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    try {
    await stressEntryPresenter.loadEntries();
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
  }

  void addStressEntry(){
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Stress Entry'),
          content: SizedBox(
            height: 300,
            width: 75, 
            child: ListView(
            children: <Widget>[
              SizedBox(
                height: 30,
                width: 75,
                child : DropdownButton<double>(
                hint: const Text(
                  'How stressed are you?',
                  style: TextStyle(color: Colors.black),
                  ),
                  dropdownColor: Colors.blue[100],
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
              TextButton(
              onPressed: () async{
                  await stressEntryPresenter.addEntry(date, stresslevel ?? 0.0);
                  //For added to a users level
                  await levelPresenter.updatelevel(25);
                  setState((){});
                  Navigator.pop(context);
              },
              child: const Text('Add Entry'),
            ),
            ],
          ),
        ),
        );
      },
    );
  });
}

final stresscont = TextEditingController();

void _delete(){
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Delete Stress Entry'),
          content: SizedBox(
            height: 200,
            width: 100, 
            child: ListView(
            children: <Widget>[
              Text("Which entry should be deleted?", style: TextStyle(fontSize: 18, color: Colors.black)),
              SizedBox(
                height: 40,
                width: 75,
                child : DropdownButton<StressEntry>(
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
                      DropdownMenuItem<StressEntry>(
                      child: Text('Please select one to delete'),
                    ),
                    ...stressEntryPresenter.entries.map(
                      (Entry) => DropdownMenuItem(value: Entry, child: Text(Entry.date.toString())),
                    ),
                  ],
                ),),
              TextButton(
              onPressed: () async{
                  await stressEntryPresenter.deleteentry(delete_index ?? StressEntry(stressLevel: 0.0));
                  //For added to a users level
                  await levelPresenter.updatelevel(-25);
                  setState((){stressEntryPresenter.entries.remove(delete_index);});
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
    final entries = stressEntryPresenter.entries;

    return Scaffold(
      appBar: AppBar(title: const Text('Stress Entries'),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.add
          ),
          onPressed: () => addStressEntry(),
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
        itemCount: entries.length,
        itemBuilder: (context, index){
          final entry = entries[index];
          return ListTile(
            title: Text(entry.date.toString()),
            subtitle: 
              Text('Stress Level: ' + entry.stressLevel.toString()),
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
    List<String> entrylist = [];
    for (var Entry in stressEntryPresenter.entries) {
      if (Entry.date.toString().toLowerCase().contains(query.toLowerCase())) {
        entrylist.add(Entry.date.toString());
      }
    }
     return ListView.builder(
      itemCount: entrylist.length,
      itemBuilder: (context, index) {
        var result = entrylist[index];
        return ListTile(title: Text(result));
      },
    );
  }
  @override
  Widget buildSuggestions(BuildContext context) {
    List<String> entrylist = [];
    for (var Entry in stressEntryPresenter.entries) {
      if (Entry.date.toString().toLowerCase().contains(query.toLowerCase())) {
        entrylist.add(Entry.date.toString());
      }
    }
     return ListView.builder(
      itemCount: entrylist.length,
      itemBuilder: (context, index) {
        var result = entrylist[index];
        return ListTile(title: Text(result));
      },
    );
  }
}