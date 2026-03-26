import 'package:flutter/material.dart';
import '../model/sleepRecord.dart';
import '../presenter/sleepRecord_presenter.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SleepRecordView extends StatefulWidget{
  const SleepRecordView({super.key});

  @override
  State<SleepRecordView> createState() => _RecordLists();
}

final RecordPresenter recordPresenter = RecordPresenter();

class _RecordLists extends State<SleepRecordView> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().listen((user) {
    if (user != null) {
      _loadRecords();
      }
    else {
      
      setState(() {
        _isLoading = false;
      });
    }});
  }

  Future<void> _loadRecords() async {
    try {
    await recordPresenter.loadRecords();
  } catch (e) {
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
  }

  @override
  Widget build(BuildContext context){
    final records = recordPresenter.records;

    return Scaffold(
      appBar: AppBar(title: const Text('Sleep Records'),
      actions: [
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
                Text('Sleep Quality: ' + record.sleepQuality.toString()),
                Text('Had Dream?: ' + record.hadDream.toString()),
                Text('Was Nightmare?: ' + record.wasNightmare.toString()),
                Text('Dream Description: ' + record.dreamDescription),
                Text('Woke up Feeling: ' + record.wakeupFeeling.toString()),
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