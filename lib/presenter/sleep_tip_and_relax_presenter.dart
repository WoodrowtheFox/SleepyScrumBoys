import '../model/sleep_tip_and_relax_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class TipAndRelaxPresenter {
  static final _auth = FirebaseAuth.instance;

  TipandRelaxModel model = TipandRelaxModel();

  final List<TipandRelaxModel> _videos = [];

  List<TipandRelaxModel> get video => _videos;

  Future<void> loadvideos() async {
    final videos = await model.loadvideorecords();
    _videos
    ..clear()
    ..addAll(videos);
  }

  Future<void> addrelaxingvideo() async {
    await model.addrelaxingvideo([]);
  }

  Future<void> updaterelaxingvideo(String id) async {
    final userId = _auth.currentUser?.uid;
    if (userId == null) return;

    TipandRelaxModel video = TipandRelaxModel();
    for(TipandRelaxModel i in _videos){
      if(i.userID == userId){video = i;}
    }

    video.relax_ids.add(id);
    await model.updaterelaxingvideo(video.relax_ids);
  }

  Future<void> deleterelaxingvideo(String id) async {
    await model.deleterelaxing(id);
  }
}