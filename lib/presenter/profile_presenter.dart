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

  Future<void> updateProfile(String name, String age, String weight, String height) async{
    final userID = _auth.currentUser?.uid;
    if(userID == null) return;

     DocumentReference userRef = FirebaseFirestore.instance.collection('profile').doc(userID);

     await userRef.update({
      'name': name,
      'age': age,
      'weight': weight,
      'height': height,
      'userID' : userID,
      });

      _profile[0].name = name;
    _profile[0].age = age;
    _profile[0].weight = weight;
    _profile[0].height = height;
  }

  String getname(){
    if(_profile.isEmpty){return ' ';}
    else{return _profile[0].name;}}

  String getage(){
    if(_profile.isEmpty){return ' ';}
    else{return _profile[0].age;}}

  String getweight(){
    if(_profile.isEmpty){return ' ';}
    else{return _profile[0].weight;}}

  String getheight(){
    if(_profile.isEmpty){return ' ';}
    else{return _profile[0].height;}}
}