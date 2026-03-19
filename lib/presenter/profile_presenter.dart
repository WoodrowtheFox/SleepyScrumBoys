import '../model/profile_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfilePresenter {
  static final _auth = FirebaseAuth.instance;

  final List<ProfileModel> _profile = [];

  List<ProfileModel> get profile => _profile;

  Future<void> loadProfile() async {
    final profile = await ProfileModel.fetchUserData();
    _profile
    ..clear()
    ..addAll(profile);

  }

  //THIS SHOULD ONLY BE USED IF A USER IS NEW
  Future<void> addProfile(String name, String age, String weight, String height) async {
    await ProfileModel.addProfile(name, age, weight, height);
    _profile.add(ProfileModel(name: name, age: age, weight: weight, height: height));
  }

  Future<void> updatename(String name) async{
    final userID = _auth.currentUser?.uid;
    if(userID == null) return;

     DocumentReference userRef = FirebaseFirestore.instance.collection('users').doc(userID);

     await userRef.update({
      'name': name,
    });
  }

  Future<void> updateage(String age) async{
    final userID = _auth.currentUser?.uid;
    if(userID == null) return;

     DocumentReference userRef = FirebaseFirestore.instance.collection('users').doc(userID);

     await userRef.update({
      'age': age,
    });
  }

  Future<void> updateweight(String weight) async{
    final userID = _auth.currentUser?.uid;
    if(userID == null) return;

     DocumentReference userRef = FirebaseFirestore.instance.collection('users').doc(userID);

     await userRef.update({
      'weight': weight,
    });
  }

  Future<void> updateheight(String height) async{
    final userID = _auth.currentUser?.uid;
    if(userID == null) return;

     DocumentReference userRef = FirebaseFirestore.instance.collection('users').doc(userID);

     await userRef.update({
      'weight': height,
    });
  }

  String getname(){return _profile[0].name;}

  String getage(){return _profile[0].age;}

  String getweight(){return _profile[0].weight;}

  String getheight(){return _profile[0].height;}
}