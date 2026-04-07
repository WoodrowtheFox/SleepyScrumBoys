import 'package:app_usage/app_usage.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ScreenTime {
  
  List<String> appname;
  List<String> apptime;
  DateTime date;

  ScreenTime({
    required this.appname,
    required this.apptime,
    required this.date,
  });

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<List<ScreenTime>> fetchUsage() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('screen_time')
      .where('userID', isEqualTo: userId)
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ScreenTime(
        appname: List<String>.from(data['screen_totals']),
        apptime: List<String>.from(data['screen_names']),
        date: (data['date'] as Timestamp).toDate(),
      );
    }).toList();
  }

  static Future<void> addUsage(List<AppUsageInfo> totals) async {
    List<String> appnames = [];
    List<String> apptimes = [];

    for(AppUsageInfo i in totals){
      appnames.add(i.appName);
      apptimes.add(i.usage.toString());
    }

    final userID = _auth.currentUser?.uid;
    if(userID == null) return;

    await _firestore.collection('screen_time').add({
      'userID' : userID,
      'screen_totals': appnames,
      'screen_names' : apptimes,
      'date' : DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day),
  });
  }

  static Future<void> updateUsage(List<AppUsageInfo> totals) async {
    final userID = _auth.currentUser?.uid;
    if (userID == null ) return;
    
    List<String> appnames = [];
    List<String> apptimes = [];

    for(AppUsageInfo i in totals){
      appnames.add(i.appName);
      apptimes.add(i.usage.toString());
    }

    final QuerySnapshot snapshot = await _firestore
    .collection('screen_time')
    .where('userID', isEqualTo: userID)
    .where('date', isEqualTo: Timestamp.fromDate(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)))
    .limit(1)
    .get();

    final docRef = snapshot.docs.first.reference;
    
    await docRef.update({
      'screen_totals': appnames,
      'screen_names' : apptimes,
    });
  }
}