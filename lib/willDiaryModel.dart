import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

class CaffeineRecord {
  final int caffeineAmount; //mg of caffeine to be inputted
  final DateTime date; //Date and time of caffeine intake


  CaffeineRecord({required this.caffeineAmount, required this.date}); 

  static final _db = FirebaseDatabase.instance.ref();
  static final _auth = FirebaseAuth.instance;

   factory CaffeineRecord.fromMap(Map<String, dynamic> map){
        return CaffeineRecord(
            caffeineAmount: map['caffeineAmount'],
            date: (map['date'] as Timestamp).toDate(),
        );
    }

  static Future<void> addCaffeineRecord() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final record = CaffeineRecord(caffeineAmount: 100, date: DateTime.now());
      await FirebaseFirestore.instance.collection('users')
      .doc(user.uid).collection('caffeineRecords').add();({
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

  final snapshot = await _db.child('assignments/$userID').get();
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