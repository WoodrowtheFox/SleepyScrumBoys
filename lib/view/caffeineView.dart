import 'package:flutter/material.dart';
import '../presenter/caffeinePresenter.dart';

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
  void initState() {
    super.initState();
    _loadData();
    _loadCaffeineEntries();
  }

  Future<void> _loadData() async {
    await caffeinePresenter.loadCaffeineEntries();
    setState(() => isLoading = false);
  }

  Future<void> _loadCaffeineEntries() async {
    final fetchedEntries = await caffeinePresenter.fetchCaffeineEntries();
    setState(() => caffeineEntries = fetchedEntries);
  }

  Future<void> _addCaffeineEntry(double caffeineAmount) async {
    await caffeinePresenter.addCaffeineEntry(caffeineAmount);
    _loadCaffeineEntries();
  }
  
  Future<void> _removeCaffeineEntry(String entry) async {
    await caffeinePresenter.removeCaffeineEntry(entry);
    _loadCaffeineEntries();
  }

void _showAddCaffeineEntryDialog(String entry) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(caffeineEntries.contains(entry) ? 'Remove Caffeine Entry?' : 'Add Caffeine Entry?'),
            content: Text('Do you want to ${caffeineEntries.contains(entry) ? 'remove' : 'add'} "$entry" ${caffeineEntries.contains(entry) ? 'from' : 'to'} your caffeine entries?'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _addCaffeineEntry(double.parse(entry.split(' mg on ')[0]));
                },
                child: Text(caffeineEntries.contains(entry) ? 'Remove' : 'Add'),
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
                  setState(() {
                    caffeineEntries.remove(entry);
                  });
                  Navigator.pop(context);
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
                icon: const Icon(Icons.refresh),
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
                    icon: Icon(
                      caffeineEntries.contains(entry) ? Icons.check : Icons.add,
                    ),
                    onPressed: () => _showAddCaffeineEntryDialog(entry),
                  ),
                  onLongPress: () => _showRemoveCaffeineEntryDialog(entry),
                );
              },
            )
            )],
        )
      );
    }
}