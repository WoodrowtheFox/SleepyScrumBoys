import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_application_1/model/level_model.dart';
import 'profile_model.dart';

class LeaderboardModel {

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  static Future<List<LevelModel>> fetchlevels() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('level')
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

  static Future<List<ProfileModel>> fetchUserData() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    final snapshot = await _firestore
      .collection('profile')
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ProfileModel(
        name: data['name'] ?? '',
        age: data['age'] ?? '',
        weight: data['weight'] ?? '',
        height: data['height'] ?? '',
        userID: data['userID'] ?? '',
        url: data['url'] ?? '',
      );
    }).toList();
}
}