import 'package:flutter_application_1/model/musicModel.dart';

class MusicPresenter {

  Future<void> addToFavorites(String songName) async {
    await MusicPage.addToFavorites(songName);
  }
}