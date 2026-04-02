import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../model/sleep_tip_and_relax_model.dart';
import '../presenter/sleep_tip_and_relax_presenter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class TipandRelaxView extends StatefulWidget{
  const TipandRelaxView({super.key});

  @override
  State<TipandRelaxView> createState() => _Videos();
}

final TipAndRelaxPresenter tipAndRelaxPresenter = TipAndRelaxPresenter();

class _Videos extends State<TipandRelaxView> {
  bool _isLoading = true;

  final youtube = TextEditingController();
  String? videoid;
  String? deleteid;

  @override
  void initState() {
    super.initState();
    FirebaseAuth.instance.authStateChanges().firstWhere((user) => user != null);
    loadvideos();
  }

  Future<void> loadvideos() async {
    try {
      await tipAndRelaxPresenter.loadvideos();
    } catch (e) {
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
  void _addavideo() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Add a new video?'),
          content: SizedBox(
            height: 150,
            width: 75, 
            child: ListView(
            children: <Widget>[
              TextField(
                  controller: youtube,
                  autofocus:  true,
                  decoration: 
                  const InputDecoration(
                    hintText: 'Please Enter the Video URL',
                    contentPadding: EdgeInsets.symmetric(vertical: 20.0, horizontal: 10.0),
                  ),
                  onChanged: (value){
                    videoid = value;
                  }
                ),
              TextButton(
              onPressed: () async{
                  if(tipAndRelaxPresenter.video.isEmpty){
                  await tipAndRelaxPresenter.addrelaxingvideo();}
                  else{await tipAndRelaxPresenter.updaterelaxingvideo(videoid ?? '');}
                  setState((){});
                  Navigator.pop(context);
              },
              child: const Text('Add Your Video'),
            ),
            ],
        ),
        ));
      },
    );
  });
  }

  void _removevideo() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
        return AlertDialog(
          title: const Text('Remove a Video'),
          content: SizedBox(
            height: 300,
            width: 75, 
            child: ListView(
            children: <Widget>[
              SizedBox(
                height: 30,
                width: 75,
                child : DropdownButton<String>(
                hint: const Text(
                  'Which Video do you want to Remove?',
                  style: TextStyle(color: Colors.black),
                  ),
                  dropdownColor: Colors.blue[100],
                  isDense: true,
                  isExpanded: true,
                  value: deleteid,
                  onChanged: (value){
                    setDialogState(() {
                      deleteid = value;
                    });
                  },
                  items: [
                    const DropdownMenuItem<String>(
                      value: ' ',
                      child: Text('Please select the video URL'),
                    ),
                    ...tipAndRelaxPresenter.video[0].getrelax().map(
                      (name) => DropdownMenuItem(value: name, child: Text(name.toString())),
                    ),
                  ],
                ),),
              TextButton(
              onPressed: () async{
                  await tipAndRelaxPresenter.deleterelaxingvideo(deleteid ?? '');
                  setState((){});
                  Navigator.pop(context);
              },
              child: const Text('Delete Video'),
            ),
            ],
          ),
        ),
        );
      },
    );
  });
  }

  @override
  Widget build(BuildContext context){
    final videos = tipAndRelaxPresenter.video;

    List<String> builder;
    if(videos.isNotEmpty){builder = videos[0].getrelax();}
    else{builder = [];}

    return Scaffold(
      appBar: AppBar(title: const Text('Relaxing Videos'),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.add
          ),
          onPressed: () => _addavideo(),
          ),
        IconButton(
          icon: const Icon(
            Icons.delete_forever
          ),
          onPressed: () => _removevideo(),
          ),
          ],
        ),
      body: 
        _isLoading
        ? const Center(child: CircularProgressIndicator())
        : ListView.builder(
        itemCount: builder.length,
        itemBuilder: (context, index){
          final video_url = videos[0].getrelax()[index];

          return InkWell(
            onTap: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (context) => YoutubePlay(video_url: video_url)));
            },
            child: Image.network(YoutubePlayer.getThumbnail(videoId: video_url)));
          
        },
      ),
    );
  }
}

class YoutubePlay extends StatefulWidget {
  const YoutubePlay({super.key, required this.video_url});

  final String video_url;

  @override
  State<YoutubePlay> createState() => Player();
}

class Player extends State<YoutubePlay> {
  late final YoutubePlayerController _controller = YoutubePlayerController(
    initialVideoId: widget.video_url,
    flags: YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
    ),
  );
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: const Text('Your Video'),),
      body: YoutubePlayer(controller: _controller)
    );
  }
}