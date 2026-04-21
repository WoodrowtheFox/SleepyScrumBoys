import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'daily_model.dart';

class StressEntry {
  final double stressLevel;
  final DateTime? date;

  StressEntry({required this.stressLevel, required this.date});

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<void> addStressEntry(StressEntry entry) async {
    final userID = _auth.currentUser?.uid;
    if (userID == null) return;

    final dailyRef = await DailyModel.getOrCreateDailyDoc(entry.date!);
    await _firestore.collection('stressEntries').add({
      'stressLevel': entry.stressLevel,
      'date': entry.date,
      'userID': userID,
      'dailyID': dailyRef.id,
    });
  }

  static Future<List<StressEntry>> fetchStressEntries() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('stressEntries')
      .where('userID', isEqualTo: userId)
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return StressEntry(
        date: (data['date'] as Timestamp?)?.toDate(),
        stressLevel: data['stressLevel'] ?? 0.0,
      );
    }).toList();
  }
}