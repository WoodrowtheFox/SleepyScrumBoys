import '../model/sleep_tip_model.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TipPresenter {
  static final _auth = FirebaseAuth.instance;

  final List<TipModel> _videos = [];

  List<TipModel> get video => _videos;

  Future<void> loadvideos() async {
    final videos = await TipModel.loadvideorecords();

    //For videos that should in all Users videos
    if(videos.isEmpty){
      videos.add(TipModel(relax_ids: ['https://www.youtube.com/watch?v=t0kACis_dJE', 'https://www.youtube.com/watch?v=aSbz27tynn8']));
    }
    _videos
    ..clear()
    ..addAll(videos);
  }

  Future<void> addrelaxingvideo(String videoid) async {
    if (_videos.isEmpty) {
    await TipModel.addrelaxingvideo([videoid]);
  } else {
    _videos[0].relax_ids.add(videoid);
    await TipModel.addrelaxingvideo(_videos[0].relax_ids);
  }}

  Future<void> deleterelaxingvideo(String id) async {
    await video[0].deleterelaxing(id);
  }
}