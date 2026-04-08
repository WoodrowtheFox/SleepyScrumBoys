import 'package:flutter_application_1/model/musicModel.dart';
import 'package:flutter/material.dart';
import '../presenter/musicPresenter.dart';

class MusicListScreen extends StatefulWidget{
  const MusicListScreen({super.key});

  @override
  State<MusicListScreen> createState() => _MusicListScreenState();

}

  class _MusicListScreenState extends State<MusicListScreen> {
    final MusicPresenter musicPresenter = MusicPresenter();
    bool isLoading = true;
    List<String> musicList = [];
    List<String> favoriteSongs = [];

    @override 
    void initState() {
    super.initState();
    _loadData();
    _loadMusic();
    }

  Future<void> _loadData() async {
    await musicPresenter.loadMusic();
    setState(() => isLoading = false);
  }

  Future<void> _loadMusic() async {
    final fetchedMusicList = await musicPresenter.fetchMusicList();
    final fetchedFavoriteSongs = await musicPresenter.fetchFavoriteSongs();
    setState() {
      musicList = fetchedMusicList;
      favoriteSongs = fetchedFavoriteSongs;
    }
  }

  Future<void> _toggleFavorite(String songName) async {
    if (favoriteSongs.contains(songName)) {
      await musicPresenter.removeFromFavorites(songName);
    } else {
      await musicPresenter.addToFavorites(songName);
    }
    _loadMusic();
    }

    void _showToggleFavoriteDialog(String songName) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text(favoriteSongs.contains(songName) ? 'Remove from Favorites?' : 'Add to Favorites?'),
            content: Text('Do you want to ${favoriteSongs.contains(songName) ? 'remove' : 'add'} "$songName" ${favoriteSongs.contains(songName) ? 'from' : 'to'} your favorites?'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  _toggleFavorite(songName);
                },
                child: Text(favoriteSongs.contains(songName) ? 'Remove' : 'Add'),
              ),
              TextButton (
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Cancel')
              )
            ]
          );
        }      
      );
    }
    
      @override
      Widget build(BuildContext context) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Music List'),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => _loadMusic(),
              )
            ],
          ),
            body:
            isLoading
            ? const Center(child: CircularProgressIndicator())
            : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text('Your Favorite Songs: ${favoriteSongs.join(', ')}'),

                ),
            ListView.builder(
              itemCount: musicList.length,
              itemBuilder: (context, index) {
                final songName = musicList[index];
                return ListTile(
                  title: Text(songName),
                  trailing: IconButton(
                    icon: Icon(
                      favoriteSongs.contains(songName) ? Icons.favorite : Icons.favorite_border,
                    ),
                    onPressed: () => _showToggleFavoriteDialog(songName),
                  ),
                );
              },
            )
              ],
        )
        );
      }
  }
