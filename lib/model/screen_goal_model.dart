import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ScreenGoal {
  
  int? goal_time;

  ScreenGoal({
    required this.goal_time,
  });

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<List<ScreenGoal>> fetchGoals() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('screen_goal')
      .where('userID', isEqualTo: userId)
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ScreenGoal(
        goal_time: data['goal'],
      );
    }).toList();
  }

  static Future<void> addgoal(int goal) async {
    final userID = _auth.currentUser?.uid;
    if(userID == null) return;

    await _firestore.collection('screen_goal').add({
      'userID' : userID,
      'goal': goal,
  });
  }

  static Future<void> updategoal(int goal) async {
    final userID = _auth.currentUser?.uid;
    if (userID == null ) return;
    

    final QuerySnapshot snapshot = await _firestore
    .collection('screen_goal')
    .where('userID', isEqualTo: userID)
    .limit(1)
    .get();

    final docRef = snapshot.docs.first.reference;
    
    await docRef.update({
      'goal': goal,
    });
  }
}