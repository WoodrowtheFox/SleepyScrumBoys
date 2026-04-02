import 'package:flutter_application_1/model/musicModel.dart';
import 'package:flutter/material.dart';
import '../presenter/musicPresenter.dart';

class MusicView extends StatefulWidget{
  const MusicView({super.key});

  @override
  State<MusicView> createState() => MusicList();

}

  class MusicList extends State<MusicView> {
    final MusicPresenter musicPresenter = MusicPresenter();
    bool isLoading = true;
    List<String> musicList = [];
    List<String> favoriteSongs = [];
    @override 
    void initState() {
      super.initState();
      _LoadMusic();
    }

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().firstWhere((user) => user != null); 
    _LoadMusic();
  }

  Future<void> _LoadMusic() async {
    try {
    await musicPresenter.LoadMusic();
  } finally {
    if (mounted) {
      setState(() {
        _isLoading = false;
      });
    }
  }
  }
  }