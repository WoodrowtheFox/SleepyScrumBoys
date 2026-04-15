import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileModel {
  String name;
  String age;
  String weight;
  String height;
  String userID;

  ProfileModel({
    this.name = ' ',
    this.age = ' ',
    this.height = ' ',
    this.weight = ' ',
    this.userID = ' ',
  });

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;
  
  static Future<List<ProfileModel>> fetchUserData() async {
    final userID = _auth.currentUser?.uid;
    if(userID == null) return [];

    final doc = await _firestore.collection('profile').doc(userID).get();

  if (doc.exists) {
    final data = doc.data()!;
    return [
      ProfileModel(
        name: data['name'] ?? '',
        age: data['age'] ?? '',
        weight: data['weight'] ?? '',
        height: data['height'] ?? '',
        userID: data['userID'] ?? '',
      )
    ];
  }
  return [];
}

  //THIS SHOULD ONLY BE USED IF A USER DOESNT HAVE AN ACCOUNT
  static Future<void> addProfile(String name, String age, String weight, String height) async {
    final userID = _auth.currentUser?.uid;
    if(userID == null) return;

    final doc = await _firestore.collection('profile').doc(userID).get();

    if(!doc.exists){
    await _firestore.collection('profile').doc(userID).set({
      'userID' : userID,
      'name': name,
      'age': age,
      'weight': weight,
      'height' : height,
    });}
  }
}