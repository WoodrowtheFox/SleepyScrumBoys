import 'package:flutter_application_1/model/musicModel.dart';

class MusicPresenter {

  final List<String> _musicList = [];
  final List<String> _favoriteSongs = [];

  Future<void> addToFavorites(String songName) async {
    await MusicPage.addToFavorites(songName);
    final fetchedFavoriteSongs = await MusicPage.fetchFavoriteSongs();
    _favoriteSongs
    ..clear()
    ..addAll(fetchedFavoriteSongs);
  }

  Future<void> removeFromFavorites(String songName) async {
    await MusicPage.removeFromFavorites(songName);
    final fetchedFavoriteSongs = await MusicPage.fetchFavoriteSongs();
    _favoriteSongs
    ..clear()
    ..addAll(fetchedFavoriteSongs);
  }

  Future<List<String>> fetchMusicList() async {
    return await MusicPage.fetchMusicList();
  }

  Future<List<String>> fetchFavoriteSongs() async {
    return await MusicPage.fetchFavoriteSongs();
  }

  Future<void> loadMusic() async {
    final fetched = await MusicPage.fetchMusicList();
    _musicList
    ..clear()
    ..addAll(fetched);
  }
}