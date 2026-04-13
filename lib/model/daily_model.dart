import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class DailyModel {
  DateTime? date;
  int total_nap_time;
  Map<String, DateTime>? meals;
  List<double>? quality;
  double caffeine_amount;
  DateTime? caffeine_last_consumed;
  double? stressLevel; 
  

  DailyModel({
    required this.date,
    required this.total_nap_time,
    required this.quality,
    required this.caffeine_amount,
    required this.caffeine_last_consumed,
    required this.meals,
    required this.stressLevel,
  });

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;
  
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
        date: (data['date'] as Timestamp?)?.toDate(),
        total_nap_time: data['total_nap_time'] ?? 0,
        meals: (data['meals'] as Map<String, dynamic>?)?.map((key,value) => MapEntry(key, (value as Timestamp).toDate())),
        quality: (data['quality'] as List<dynamic>?)?.map((e) => e as double).toList(),
        caffeine_amount: data['caffeine_amount'] ?? 0.0,
        caffeine_last_consumed: (data['caffeine_last'] as Timestamp?)?.toDate(),
        stressLevel: data['stresslevel'] ?? 0.0
      );
    }).toList();
}

  static Future<void> addDaily(DateTime date, int total_nap_time, Map<String, DateTime> meals, double quality, double caffeine_amount, DateTime caffeine_last_consumed, double stresslevel) async {
    final userID = _auth.currentUser?.uid;
    if(userID == null) return;

    await _firestore.collection('daily').add({
      'userID' : userID,
      'date': date,
      'total_nap_time': total_nap_time,
      'meals': meals,
      'quality' : [quality],
      'caffeine_amount': caffeine_amount,
      'caffeine_last' : caffeine_last_consumed,
      'stresslevel': stresslevel
    });
  }

  static Future<void> deletedaily(DailyModel daily) async {
    var result = await _firestore
    .collection('daily')
    .where('date', isEqualTo: daily.date)
    .limit(1)
    .get();

    for (var doc in result.docs) {
      await doc.reference.delete();
    }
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