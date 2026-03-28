import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class StressEntry{
    final double stressLevel; //variable for recording level of stress in day up to this point
    final DateTime date = DateTime.now();

    StressEntry({required this.stressLevel, date});


    factory StressEntry.fromMap(Map<String, dynamic> map){
        return StressEntry(
            stressLevel: map['stresslevel'],
            date: (map['date'] as Timestamp).toDate(),
        );
    }

    static final _firestore = FirebaseFirestore.instance;
    static final _auth = FirebaseAuth.instance;
    
    static Future<List<StressEntry>> fetchEntries() async {
    final userID = _auth.currentUser?.uid;
    
    if (userID == null) return [];

    final snapshot = await _firestore
        .collection('stressentry')
        .where('userID', isEqualTo: userID)
        .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return StressEntry(
          stressLevel: data['stresslevel'],
          date: data['date'],
        );
      }).toList();
  }
  static Future<void> addEntry(StressEntry stress) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _firestore.collection('stressentry').doc(userId).set({
      'userID' : userId,
      'date': DateTime.now(),
      'stresslevel': stress.stressLevel,
    });
  }
  static Future<void> deleteentry(StressEntry entry) async {
    var result = await _firestore
    .collection('stressentry')
    .where('date', isEqualTo: entry.date)
    .limit(1)
    .get();

    for (var doc in result.docs) {
      await doc.reference.delete();
    }
  }
}