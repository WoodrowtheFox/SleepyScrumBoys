import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileModel {
  String name;
  String age;
  String weight;
  String height;

  ProfileModel({
    this.name = ' ',
    this.age = ' ',
    this.height = ' ',
    this.weight = ' ',
  });

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;
  
  static Future<List<ProfileModel>> fetchUserData() async {
    final userID = _auth.currentUser?.uid;
    if(userID == null) return [];

    final snapshot = await _firestore
      .collection('profile')
      .where('userID', isEqualTo: userID)
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return ProfileModel(
        name: data['name'],
        age: data['age'],
        weight: data['weight'],
        height: data['height'],
      );
    }).toList();
  }

  //THIS SHOULD ONLY BE USED IF A USER DOESNT HAVE AN ACCOUNT
  static Future<void> addProfile(String name, String age, String weight, String height) async {
    final userID = _auth.currentUser?.uid;
    if(userID == null) return;

    await _firestore.collection('profile').add({
      'name': name,
      'age': age,
      'weight': weight,
      'height' : height,
    });
  }
}