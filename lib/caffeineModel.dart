import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

class CaffeineRecord {
  final double caffeineAmount; //mg of caffeine to be inputted
  final DateTime date; //Date and time of caffeine intake

//User will input caffeine intake mainly to be aware of it (will be displayed in widget), but
//app my recommend less caffeine for a given day if the previous day had a high caffeine
//intake and a poor sleep quality. Thus, will be included in calculation.

  CaffeineRecord({required this.caffeineAmount, required this.date}); 

  static final _db = FirebaseDatabase.instance.ref();
  static final _auth = FirebaseAuth.instance;

   factory CaffeineRecord.fromMap(Map<String, dynamic> map){
        return CaffeineRecord(
            caffeineAmount: map['caffeineAmount'],
            date: (map['date'] as Timestamp).toDate(),
        );
    }

  static Future<void> addCaffeineRecord(CaffeineRecord record) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance.collection('users')
      .doc(user.uid).collection('caffeineRecords').add(<String, dynamic>{});({
        'caffeineAmount' : record.caffeineAmount,
        'date' : record.date,

      });

      final newRef = _db.child('caffeineRecords/${user.uid}').push();
      await newRef.set({
      'caffeineAmount': record.caffeineAmount,
      'date': record.date,
    });
    }
  }

  static Future<List<CaffeineRecord>> fetchCaffeineRecords() async {
  final userID = _auth.currentUser?.uid;
  if (userID == null) return [];

  final snapshot = await _db.child('caffeineRecords/$userID').get();
  final List<CaffeineRecord> caffeineRecords = [];

  if (snapshot.exists) {
    final data = Map<String, dynamic>.from(snapshot.value as Map);
    data.forEach((key, value) {
      caffeineRecords.add(CaffeineRecord(
        caffeineAmount: value['caffeineAmount'],
        date: value['date'],
      ));
    });
  }
  return caffeineRecords;
}

}