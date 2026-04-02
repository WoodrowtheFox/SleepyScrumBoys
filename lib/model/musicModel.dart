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
}