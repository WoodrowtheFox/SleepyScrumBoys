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
    }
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
      appBar: AppBar(
        title: Text('Sleep Leaderboard'),
        actions: [
          IconButton(
            onPressed: reload, 
            icon: Icon(Icons.refresh))
        ],
        ),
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
          return SizedBox(
          height: 30,
          child: Text('Place: ' + place.toString() + ' User: ' + profile.name + ' Rank: ' + level.rank.toString(),
          style: TextStyle(
          fontSize: 24.0, 
          fontWeight: FontWeight.bold,)));
        },
      ),
    );
  } 
}