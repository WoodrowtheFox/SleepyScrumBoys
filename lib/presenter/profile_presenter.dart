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

  Future<void> updatename(String name) async{
    await ProfileModel.updatename(name);
    _profile[0].name = name;
  }

  Future<void> updateage(String age) async{
    await ProfileModel.updateage(age);
    _profile[0].age = age;
  }

  Future<void> updateweight(String weight) async{
    await ProfileModel.updateweight(weight);
    _profile[0].weight = weight;
  }

  Future<void> updateheight(String height) async{
    await ProfileModel.updateheight(height);
    _profile[0].height = height;
  }

  Future<void> updategender(String gender) async{
    await ProfileModel.updategender(gender);
    _profile[0].gender = gender;
  }

  Future<void> updateimage(String url) async {
      ProfileModel.updateimageurl(url);
    _profile[0].url = url;
  }
}