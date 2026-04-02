import 'package:flutter_application_1/model/musicModel.dart';

class MusicPresenter {

  Future<void> addToFavorites(String songName) async {
    await MusicPage.addToFavorites(songName);
  }

  Future<void> removeFromFavorites(String songName) async {
    await MusicPage.removeFromFavorites(songName);
  }

  Future<List<String>> fetchMusicList() async {
    return await MusicPage.fetchMusicList();
  }

  Future<List<String>> fetchFavoriteSongs(dynamic auth) async {
    return await MusicPage.fetchFavoriteSongs(auth);
  }
}