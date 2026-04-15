import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class LevelModel {
  
  double? level;
  double rank;
  String userID;

  LevelModel({
    required this.level,
    this.rank = 0,
    this.userID = '',
  });

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<List<LevelModel>> fetchlevel() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('level')
      .where('userID', isEqualTo: userId)
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return LevelModel(
        level: data['curr_level'] ?? 0,
        rank: data['rank'],
        userID: data['userID'] ?? '',
      );
    }).toList();
  }

  static Future<void> initlevel() async {
    final userID = _auth.currentUser?.uid;
    if(userID == null) return;

    final snapshot = await _firestore
      .collection('level')
      .where('userID', isEqualTo: userID)
      .get();
    
    if(snapshot.docs.isEmpty){
    await _firestore.collection('level').add({
      'userID' : userID,
      'curr_level': 0.0,
      'rank' : 0.0
  });}
  }

  Future<void> updatelevel(double points) async {
    double total = level ?? 0;

    rank = (total / 1000).floorToDouble(); 

    final userID = _auth.currentUser?.uid;
    if (userID == null ) return;
    final snapshot = await _firestore
    .collection('level')
    .where('userID', isEqualTo: userID)
    .limit(1)
    .get();

    final docRef = snapshot.docs.first.reference;
    
    await docRef.update({
      'curr_level': level,
      'rank' : rank
    });
  }
}