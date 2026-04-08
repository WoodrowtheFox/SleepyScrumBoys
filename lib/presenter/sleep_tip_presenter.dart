import '../model/sleep_tip_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TipPresenter {
  static final _auth = FirebaseAuth.instance;

  TipModel model = TipModel();

  final List<TipModel> _videos = [];

  List<TipModel> get video => _videos;

  Future<void> loadvideos() async {
    final videos = await model.loadvideorecords();
    _videos
    ..clear()
    ..addAll(videos);
  }

  Future<void> addrelaxingvideo(String videoid) async {
    if (_videos.isEmpty) {
    await model.addrelaxingvideo([videoid]);
  } else {
    _videos[0].relax_ids.add(videoid);
    await model.addrelaxingvideo(_videos[0].relax_ids);
  }}

  Future<void> deleterelaxingvideo(String id) async {
    await model.deleterelaxing(id);
  }
}