import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

class CaffeineEntry {
  final double caffeineAmount; //mg of caffeine to be inputted
  final DateTime date; //Date and time of caffeine intake

//User will input caffeine intake mainly to be aware of it (will be displayed in widget), but
//app my recommend less caffeine for a given day if the previous day had a high caffeine
//intake and a poor sleep quality. Thus, will be included in calculation.

  CaffeineEntry({required this.caffeineAmount, required this.date}); 

  static final _db = FirebaseDatabase.instance.ref();
  static final _auth = FirebaseAuth.instance;

   factory CaffeineEntry.fromMap(Map<String, dynamic> map){
        return CaffeineEntry(
            caffeineAmount: map['caffeineAmount'],
            date: (map['date'] as Timestamp).toDate(),
        );
    }

  static Future<void> addCaffeineEntry(CaffeineEntry entry) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users')
      .doc(user.uid).collection('caffeineEntries').add(<String, dynamic>{});({
        'caffeineAmount' : entry.caffeineAmount,
        'date' : entry.date,

      });

      final newRef = _db.child('caffeineEntries/${user.uid}').push();
      await newRef.set({
      'caffeineAmount': entry.caffeineAmount,
      'date': entry.date,
    });
    }
  }

  static Future<void> removeCaffeineEntry(String entry) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final snapshot = await _db.child('caffeineEntries/${user.uid}').get();
      if (snapshot.exists) {
        for (final child in snapshot.children) {
          if (child.child('caffeineAmount').value.toString() == entry) {
            await child.ref.remove();
            break;
          }
        }
      }
    }
  }

  static Future<List<CaffeineEntry>> fetchCaffeineEntries() async {
  final userID = _auth.currentUser?.uid;
  if (userID == null) return [];

  final snapshot = await _db.child('caffeineEntries/$userID').get();
  final List<CaffeineEntry> caffeineEntries = [];

  if (snapshot.exists) {
    final data = Map<String, dynamic>.from(snapshot.value as Map);
    data.forEach((key, value) {
      caffeineEntries.add(CaffeineEntry(
        caffeineAmount: value['caffeineAmount'],
        date: value['date'],
      ));
    });
  }
  return caffeineEntries;
}

}