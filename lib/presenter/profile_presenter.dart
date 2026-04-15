import '../model/profile_model.dart';

class ProfilePresenter {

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
    await ProfileModel.updateuserdata(name, age, weight, height);
    _profile[0].name = name;
    _profile[0].age = age;
    _profile[0].weight = weight;
    _profile[0].height = height;
  }

  Future<void> updateimage(String url) async {
      ProfileModel.updateimageurl(url);
    _profile[0].url = url;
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
  
  String geturl(){
    if(_profile.isEmpty){return ' ';}
    else{return _profile[0].url;}}
}