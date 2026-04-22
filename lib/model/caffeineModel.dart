import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'daily_model.dart';

class CaffeineEntry {
  final double caffeineAmount; //mg of caffeine to be inputted
  final DateTime? date; //Date and time of caffeine intake

//User will input caffeine intake mainly to be aware of it (will be displayed in widget), but
//app my recommend less caffeine for a given day if the previous day had a high caffeine
//intake and a poor sleep quality. Thus, will be included in calculation.

  CaffeineEntry({required this.caffeineAmount, required this.date}); 

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<void> addCaffeineEntry(CaffeineEntry entry) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final dailyRef = await DailyModel.getOrCreateDailyDoc(entry.date!);
      await _firestore.collection('caffeineEntries').add({
        'caffeineAmount' : entry.caffeineAmount,
        'date' : entry.date,
        'userID' : user.uid,
        'dailyID' : dailyRef.id,
      });
    }
  }

  static Future<void> removeCaffeineEntry(String entry) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
    
    final amount = double.tryParse(entry.split(' mg on ')[0]);
    var result = await _firestore
        .collection('caffeineEntries')
        .where('userID', isEqualTo: user.uid)
        .where('caffeineAmount', isEqualTo: amount)
        .limit(1)
        .get();
    for (var doc in result.docs) {
      await doc.reference.delete();
    }
  }
}

  static Future<List<CaffeineEntry>> fetchCaffeineEntries() async {
  final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('caffeineEntries')
      .where('userID', isEqualTo: userId)
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return CaffeineEntry(
        date: (data['date'] as Timestamp?)?.toDate(),
        caffeineAmount: data['caffeineAmount'] ?? 0.0
      );
    }).toList();
}
}