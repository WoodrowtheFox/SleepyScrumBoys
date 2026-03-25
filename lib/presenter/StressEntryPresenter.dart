import 'package:flutter/foundation.dart';
import '../model/stressEntryModel.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StressEntryPresenter {
  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  final List<StressEntry> _entries = [];

  List<StressEntry> get entries => _entries;

  Future<void> loadEntries() async {
    final fetched = await StressEntry.fetchEntries();
    _entries
      ..clear()
      ..addAll(fetched);
  }

  Future<void> addEntry(double stressLevel) async {
    final entry = StressEntry(
      stressLevel: stressLevel,
      date: DateTime.now(),
    );
    await StressEntry.addEntry(entry);
    _entries.add(entry);
  }

  Future<void> deleteentry(String date) async {
    var result = await _firestore
    .collection('stressentry')
    .where('date', isEqualTo: date)
    .limit(1)
    .get();

    for (var doc in result.docs) {
      await doc.reference.delete();
    }
  }
}