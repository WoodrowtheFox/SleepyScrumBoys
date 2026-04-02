import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';

class MusicPage{
  List<String> musicList = [];
  List<String> favoriteSongs = [];
  
  static final _db = FirebaseDatabase.instance.ref();
  static final _auth = FirebaseAuth.instance;

  static Future<void> addToFavorites(String songName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final newRef = _db.child('favoriteSongs/${user.uid}').push();
      await newRef.set({
        'songName': songName,
      });
    }
  }

  static Future<List<String>> fetchMusicList() async {
    //This is a placeholder for fetching music list from an API or database.
    return ['Song A', 'Song B'];
  }

  static Future<List<String>> fetchFavoriteSongs(dynamic auth) async {
    final userID = auth.currentUser?.uid;
    if (userID == null) return [];
    final snapshot = await _db.child('favoriteSongs/$userID').get();
    final List<String> favoriteSongs = [];
    if (snapshot.exists) {
      for (final child in snapshot.children) {
        favoriteSongs.add(child.child('songName').value as String);
      }
    }
    return favoriteSongs;
  }

  static Future<void> removeFromFavorites(String songName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      final snapshot = await _db.child('favoriteSongs/${user.uid}').get();
      if (snapshot.exists) {
        for (final child in snapshot.children) {
          if (child.child('songName').value == songName) {
            await child.ref.remove();
            break;
          }
        }
      }
    }
  }
}