import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
  @override
  Widget build(BuildContext context){
    final profiles = leaderboardPresenter.profiles;
    final levels = leaderboardPresenter.level;
    return Scaffold(
      appBar: AppBar(title: Text('Sleep Leaderboard'),),
      body: 
        _isLoading
        ? const Center(child: CircularProgressIndicator())
        : ListView.separated(
        itemCount: profiles.length,
        separatorBuilder: (context, index) => const SizedBox(height: 30),
        itemBuilder: (context, index){
          final profile = profiles[index];
          final level = levels[index];
          final place = index + 1;
          return SizedBox(
          height: 500,
          child: Text('Place: ' + place.toString() + ' User: ' + profile.name + ' Rank: ' + level.rank.toString(),
          style: TextStyle(
          fontSize: 24.0, 
          fontWeight: FontWeight.bold,)));
        },
      ),
    );
  } 
}