import '../model/sleep_tip_model.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';

class TipPresenter {
  static final _auth = FirebaseAuth.instance;

  final List<TipModel> _videos = [];

  List<TipModel> get video => _videos;

  Future<void> loadvideos() async {
    final videos = await TipModel.loadvideorecords();

    //For videos that should in all Users videos
    if(videos.isEmpty){
      videos.add(TipModel(relax_ids: ['https://www.youtube.com/watch?v=t0kACis_dJE', 'https://www.youtube.com/watch?v=aSbz27tynn8'], relax_titles: ['6 tips for better sleep | Sleeping with Science, a TED series',
      'Zora\'s Domain [12 Hours] - Zelda Ocarina of Time']));
    }
    _videos
    ..clear()
    ..addAll(videos);
  }

  Future<void> addrelaxingvideo(String videoid) async {
  String title = "Unknown Title";
  var yt = YoutubeExplode();
  try {
    // This gets the video metadata without a player
    var video = await yt.videos.get(videoid); 
    title = video.title;
  } catch (e) {
  } finally {
    yt.close();}

    if (_videos.isEmpty) {
    await TipModel.addrelaxingvideo([videoid], [title]);
  } else {
    _videos[0].relax_ids.add(videoid);
    _videos[0].relax_titles.add(title);
    await TipModel.addrelaxingvideo(_videos[0].relax_ids, _videos[0].relax_titles);
  }}

  Future<void> deleterelaxingvideo(String id) async {
    await _videos[0].deleterelaxing(id);
  }
}