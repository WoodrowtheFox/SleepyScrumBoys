import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/presenter/badge_presenter.dart';
import '../presenter/leaderboard_presenter.dart';

class BadgeView extends StatefulWidget {
  const BadgeView({super.key});

  @override
  State<BadgeView> createState() => Badges();
}

final BadgePresenter badgePresenter = BadgePresenter();

class Badges extends State<BadgeView> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().firstWhere((user) => user != null); 
    _loadbadges();
    badgePresenter.dailycheck();
    badgePresenter.recordcheck();
    badgePresenter.rankcheck();
    badgePresenter.screencheck();
  }

  Future<void> _loadbadges() async {
    try {
      await badgePresenter.loadlevels();
      await badgePresenter.loadprofile();
      await badgePresenter.loaddaily();
      await badgePresenter.loadrecords();
      await badgePresenter.loadtimes();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  Future<void> reload() async {
    badgePresenter.badges.clear();
    badgePresenter.badges.add("Created an account");
    setState(() {
          _isLoading = true;
        });
    try {
      await badgePresenter.loadlevels();
      await badgePresenter.loadprofile();
      await badgePresenter.loaddaily();
      await badgePresenter.loadrecords();
      await badgePresenter.loadtimes();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
    badgePresenter.dailycheck();
    badgePresenter.recordcheck();
    badgePresenter.rankcheck();
    badgePresenter.screencheck();
  }
  @override
  Widget build(BuildContext context){
    final badges = badgePresenter.badges;
    return Scaffold(
      appBar: AppBar(
        title: Text('Your Badges'),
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
        itemCount: badges.length,
        separatorBuilder: (context, index) => const SizedBox(height: 30),
        itemBuilder: (context, index){
          final badge = badges[index];
          return SizedBox(
          height: 30,
          child: Text(badge,
          style: TextStyle(
          fontSize: 24.0, 
          fontWeight: FontWeight.bold,)));
        },
      ),
    );
  } 
}