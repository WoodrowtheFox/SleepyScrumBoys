import 'package:flutter/material.dart';
import '../presenter/caffeinePresenter.dart';
import 'package:flutter_dropdown_alert/alert_controller.dart';
import 'package:flutter_dropdown_alert/model/data_alert.dart';
import '../presenter/level_presenter.dart';
final LevelPresenter levelPresenter = LevelPresenter();

class CaffeineEntryScreen extends StatefulWidget {
  const CaffeineEntryScreen({super.key});

  @override
  State<CaffeineEntryScreen> createState() => _CaffeineEntryScreenState();
}

class _CaffeineEntryScreenState extends State<CaffeineEntryScreen> {
  final CaffeineEntryPresenter caffeinePresenter = CaffeineEntryPresenter();
  bool isLoading = true;
  List<String> caffeineEntries = [];

  @override
  void dispose() {
    super.dispose();
  }
  @override
  void initState() {
    super.initState();
    _loadCaffeineEntries();
  }

  Future<void> _loadCaffeineEntries() async {
    setState(() => isLoading = true);
    final fetchedEntries = await caffeinePresenter.fetchCaffeineEntries();
    if(mounted){
    setState(() {
      caffeineEntries = fetchedEntries;
      isLoading = false;
    });}
  }

  Future<void> _addCaffeineEntry(double caffeineAmount) async {
    await caffeinePresenter.addCaffeineEntry(caffeineAmount);
    await _loadCaffeineEntries();
    await levelPresenter.updatelevel(75);
    AlertController.show("Points Notification", "You got 75 points!", TypeAlert.success);
  }
  
  Future<void> _removeCaffeineEntry(String entry) async {
    await caffeinePresenter.removeCaffeineEntry(entry);
    await _loadCaffeineEntries();
  }

void _showAddCaffeineEntryDialog() {
      final caffiene = TextEditingController();
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Add a Caffiene Entry'),
            content: TextField(
              controller: caffiene,
              decoration: const InputDecoration(
                labelText: 'Caffiene amount (mg)',
                hintText: ' e.g 95', 
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _addCaffeineEntry(double.tryParse(caffiene.text) ?? 0.0);
                },
                child: Text('Add'),
              ),
              TextButton (
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Cancel')
              )
            ]
          );
        }      
      );
    }

void _showRemoveCaffeineEntryDialog(String entry) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Remove Caffeine Entry?'),
            content: Text('Do you want to remove "$entry" from your caffeine entries?'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _removeCaffeineEntry(entry);
                },
                child: const Text('Remove'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('Cancel'),
              )
            ]
          );
        }
      );
}

@override
      Widget build(BuildContext context) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Caffeine Tracker'),
            actions: [
              IconButton(
                icon: Icon(Icons.refresh),
                onPressed: () => _loadCaffeineEntries(),
              ),
            ],
          ),
            body:
            isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text('Your Caffeine Entries: ${caffeineEntries.join(', ')}'),

                ),
            Expanded(child: 
            ListView.builder(
              itemCount: caffeineEntries.length,
              itemBuilder: (context, index) {
                final entry = caffeineEntries[index];
                return ListTile(
                  title: Text(entry),
                  trailing: IconButton(
                    icon: const Icon(Icons.check),
                    onPressed: () => _showRemoveCaffeineEntryDialog(entry),
                  ),
                );
              },
            ),)]),
          floatingActionButton: FloatingActionButton(
          heroTag: 'caffiene-tag',
          onPressed: _showAddCaffeineEntryDialog,
          backgroundColor: Theme.of(context).colorScheme.primary,
          child: Icon(Icons.add, color: Theme.of(context).colorScheme.onPrimary),
            ),
        );
    }
}