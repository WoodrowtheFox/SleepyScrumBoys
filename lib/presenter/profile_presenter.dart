import '../model/profile_model.dart';

class ProfilePresenter {

  ProfileModel profile = new ProfileModel();

  void updatename(String name){
    profile.name = name;
  }

  void updateage(int age){
    profile.age = age;
  }

  void updateweight(int weight){
    profile.weight = weight;
  }

  void updateheight(int height){
    profile.height = height;
  }

  String getname(){return profile.name;}

  int getage(){return profile.age;}

  int getweight(){return profile.weight;}

  int getheight(){return profile.height;}
}