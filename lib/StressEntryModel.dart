import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class StressEntry{

    final double stressLevel; //variable for recording level of stress in day up to this point
    DateTime date;

    StressEntry({required this.stressLevel, required this.date});


    factory StressEntry.fromMap(Map<String, dynamic> map){
        return StressEntry(
            stressLevel: map['stressLevel'],
            date: (map['date'] as Timestamp).toDate(),
        );
    }

    static final _firestore = FirebaseFirestore.instance;


    static Future<List<StressEntry>> fetchEntries() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final snapshot = await _firestore
      .collection('users')
      .doc(uid)
      .collection('stressEntries')
      .get();

    return snapshot.docs
      .map((doc) => StressEntry.fromMap(doc.data()))
      .toList();
}
    static Future<void> addEntry(StressEntry entry) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('stressEntries')
        .add({
          'stressLevel': entry.stressLevel,
          'date': entry.date,
        });
  }

  
 // static Future<void> deleteCourse(String courseId) async {
   // await _firestore.collection('courses').doc(courseId).delete();
  //}
}