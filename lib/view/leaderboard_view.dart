import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/model/level_model.dart';
import 'package:flutter_application_1/model/profile_model.dart';
import '../presenter/leaderboard_presenter.dart';

class LeaderboardView extends StatefulWidget {
  const LeaderboardView({super.key});

  @override
  State<LeaderboardView> createState() => Leaderboard();
}

final LeaderboardPresenter leaderboardPresenter = LeaderboardPresenter();

class Leaderboard extends State<LeaderboardView> {
  bool _isLoading = true;
  String url_current = '';

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().firstWhere((user) => user != null); 
    _loadLeaderboard();
  }

  Future<void> _loadLeaderboard() async {
    try {
      await leaderboardPresenter.loadlevels();
      await leaderboardPresenter.loadprofile();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  Future<void> reload() async{
    setState(() {
    _isLoading = true;
  });
    try {
      await leaderboardPresenter.loadlevels();
      await leaderboardPresenter.loadprofile();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }}
  void displayuserinfo(ProfileModel profile, LevelModel level){
    setState(() {
      url_current = profile.url;
    });
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(profile.name), 
            content: SizedBox(
            height: 250,
            width: 100, 
            child: ListView(
              children: <Widget>[
                CircleAvatar(
                  backgroundImage: (url_current != null && url_current.trim().isNotEmpty)
                  ? NetworkImage(url_current) 
                  : AssetImage('images/Flutter.png'),
                  radius: 50,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 15),
                Text('Rank: ' + level.rank.toString()),
                const SizedBox(height: 15),
                Text('Level: ' + level.rank.toString()),
              ],
            ),),
            actions: [
              TextButton (
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Close')
              )
            ]
          );});
        }      
  @override
  Widget build(BuildContext context){
    final profiles = leaderboardPresenter.profiles;
    final levels = leaderboardPresenter.level;

    levels.sort((a, b) => b.rank.compareTo(a.rank));
    List<ProfileModel> sortedprofiles = [];

    for(LevelModel l in levels){
    for(ProfileModel i in profiles){
      if(i.userID == l.userID){
        sortedprofiles.add(i);
      }
    }}
    return Scaffold(
      appBar: AppBar(title: Text('Sleep Leaderboard'),),
      body: 
        _isLoading
        ? const Center(child: CircularProgressIndicator())
        : ListView.separated(
        itemCount: sortedprofiles.length,
        separatorBuilder: (context, index) => const SizedBox(height: 30),
        itemBuilder: (context, index){
          final profile = sortedprofiles[index];
          final level = levels[index];
          final place = index + 1;
          return ElevatedButton.icon(
          icon: Icon(Icons.leaderboard),
          label: Text('Place: ' + place.toString()),
          onPressed: () => displayuserinfo(profile, level),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
            foregroundColor: Colors.black,
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'leaderboard-non-home',
        onPressed: () => reload(),
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: Icon(Icons.refresh),
      ),
    );
  } 
}