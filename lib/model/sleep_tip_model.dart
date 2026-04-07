import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TipModel {
  List<String> relax_ids;
  String? userID;

  TipModel({
    this.relax_ids = const ['https://www.youtube.com/watch?v=t0kACis_dJE'],
  });

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  Future<List<TipModel>> loadvideorecords() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    userID = userId;

    final snapshot = await _firestore
      .collection('youtube_ids')
      .where('userID', isEqualTo: userId)
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return TipModel(
        relax_ids: List<String>.from(data['relaxID'] ?? []),
      );
    }).toList();
  }

  Future<void> addrelaxingvideo(List<String> relax) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    await _firestore.collection('youtube_ids').doc(userId).set({
      'userID' : userId,
      'relaxID' : relax,
    });
  }
  Future<void> deleterelaxing(String id) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    relax_ids.remove(id);

    await _firestore.collection('youtube_ids').doc(userId).set({
      'userID' : userId,
      'relaxID' : relax_ids,
    });
  }

  List<String> getrelax() {
    return relax_ids;
  }
}