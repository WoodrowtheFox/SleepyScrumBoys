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


    static Future<List<StressEntry>> fetchCourses() async {
    final stressLevel = _auth.currentUser?.uid;
    
    if (userId == null) return [];

    final snapshot = await _firestore
        .collection('courses')
        .where('userId', isEqualTo: userId)
        .get();
        debugPrint('Fetching courses for user: $snapshot');

      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Course(
          id: doc.id,
          name: data['name'],
          description: data['description'],
        );
      }).toList();
  }
  static Future<void> addCourse(String name, String? description) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    await _firestore.collection('courses').add({
      'name': name,
      'description': description,
      'userId': userId,
    });
  }
  static Future<void> deleteCourse(String courseId) async {
    await _firestore.collection('courses').doc(courseId).delete();
  }


    

}