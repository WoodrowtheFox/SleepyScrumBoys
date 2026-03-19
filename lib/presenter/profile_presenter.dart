import '../model/profile_model.dart';

class ProfilePresenter {

  ProfileModel profile = new ProfileModel();

  void updatename(String name){
    profile.name = name;
  }

  void updateage(String age){
    profile.age = age;
  }

  void updateweight(String weight){
    profile.weight = weight;
  }

  void updateheight(String height){
    profile.height = height;
  }

  String getname(){return profile.name;}

  String getage(){return profile.age;}

  String getweight(){return profile.weight;}

  String getheight(){return profile.height;}
}