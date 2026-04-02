import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TipandRelaxModel {
  List<String> relax_ids;
  List<String>? tip_ids;
  String? userID;

  TipandRelaxModel({
    this.relax_ids = const [],
    this.tip_ids,
  });

  static final _firestore = FirebaseFirestore.instance;
  static final _auth = FirebaseAuth.instance;

  Future<List<TipandRelaxModel>> loadvideorecords() async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return [];

    userID = userId;

    final snapshot = await _firestore
      .collection('youtube_ids')
      .where('userID', isEqualTo: userId)
      .get();

    return snapshot.docs.map((doc) {
      final data = doc.data();
      return TipandRelaxModel(
        relax_ids: data['relaxID'],
        tip_ids: data['tipID'],
      );
    }).toList();
  }

  Future<void> addrelaxingvideo(List<String> relax) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    await _firestore.collection('youtube_ids').add({
      'userID' : userId,
      'relaxID' : relax,
      'tipID' : tip_ids,
    });
  }

  Future<void> updaterelaxingvideo(List<String> relax) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;
    
    await _firestore.collection('youtube_ids').doc(userId).set({
      'userID' : userId,
      'relaxID' : relax,
      'tipID' : tip_ids,
    });
  }
  
  Future<void> deleterelaxing(String id) async {
    final userId = _auth.currentUser?.uid;

    relax_ids.remove(id);

    await _firestore.collection('youtube_ids').doc(userId).set({
      'userID' : userId,
      'relaxID' : relax_ids,
      'tipID' : tip_ids,
    });
  }

  List<String> getrelax() {
    return relax_ids;
  }

  List<String> gettips() {
    return tip_ids ?? [];
  }
}