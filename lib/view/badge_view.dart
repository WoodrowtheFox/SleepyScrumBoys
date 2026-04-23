import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_application_1/presenter/badge_presenter.dart';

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
    badgePresenter.rankcheck();
    badgePresenter.recordcheck();
    badgePresenter.dailycheck();
    badgePresenter.screencheck();
  }
  @override
  Widget build(BuildContext context){
    final badges = badgePresenter.badges;
    final images = badgePresenter.images;
    return Scaffold(
      appBar: AppBar(title: Text('Your Current Badges')),
      body: 
        _isLoading
        ? const Center(child: CircularProgressIndicator())
        : ListView.separated(
        itemCount: badges.length,
        separatorBuilder: (context, index) => const SizedBox(height: 30),
        itemBuilder: (context, index){
          final badge = badges[index];
          final image = images[index];
          return ElevatedButton.icon(
          //Change based on what group thinks
          onPressed: () => print('Filler'),
          icon: Center(child: CircleAvatar(
            backgroundImage: AssetImage(image),
            radius: 25,
          )),
          label: Text(badge,
                  style: TextStyle(
                  fontSize: 24.0, 
                  fontWeight: FontWeight.bold,)),
        );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'badges-non-home',
        onPressed: () => reload(),
        backgroundColor: Theme.of(context).colorScheme.primary,
        child: Icon(Icons.refresh),
      ),
    );
  } 
}