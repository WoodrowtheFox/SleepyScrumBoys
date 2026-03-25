import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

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
        .where('userId', isEqualTo: userID)
        .get();
        debugPrint('Fetching Stress Entry for user: $snapshot');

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
  static Future<void> deleteentry(String entryID) async {
    await _firestore.collection('stressentry').doc(entryID).delete();
  }


    

}