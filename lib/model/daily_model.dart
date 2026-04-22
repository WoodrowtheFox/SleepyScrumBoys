import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DailyModel {
   DateTime date;

  DailyModel({
    required this.date,
  });

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;
  
  static Future<DocumentReference> getOrCreateDailyDoc(DateTime date) async {
    final userID = _auth.currentUser?.uid;
    if (userID == null) throw Exception('No user logged in');

    final dateStr = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    final docId = '${userID}_$dateStr';
    final docRef = _firestore.collection('daily').doc(docId);

    final doc = await docRef.get();
    if (!doc.exists) {
      await docRef.set({
        'date': date,
        'userID': userID,
      });
    }
    return docRef;
  }

  static Future<List<DailyModel>> fetchDailydata() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('daily')
      .where('userID', isEqualTo: userId)
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return DailyModel(
        date: (data['date'] as Timestamp).toDate(),
      );
    }).toList();
  }
  static Future<void> updateDaily(DateTime date ,int addtonap, String mealname, DateTime mealtime, double addedquality, double addedCaffiene, DateTime caffeine_last_consumed, double stresslevel) async {
    final userID = _auth.currentUser?.uid;
    if (userID == null ) return;
    

    final QuerySnapshot snapshot = await _firestore
    .collection('daily')
    .where('userID', isEqualTo: userID)
    .where('date', isEqualTo: Timestamp.fromDate(date))
    .limit(1)
    .get();

    final docRef = snapshot.docs.first.reference;
    
    await docRef.update({
      'total_nap_time' : FieldValue.increment(addtonap),
      'meals.$mealname': mealtime,
      'quality' : FieldValue.arrayUnion([addedquality]),
      'caffeine_amount' : FieldValue.increment(addedCaffiene),
      'caffeine_last' : caffeine_last_consumed,
      'stresslevel' : stresslevel
    });
  }
}