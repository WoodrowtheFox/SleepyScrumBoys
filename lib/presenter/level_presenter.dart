import '../model/level_model.dart';

final List<LevelModel> _level = [];

class LevelPresenter {

  List<LevelModel> get level => _level;

  Future<void> loadlevels() async {
    final level = await LevelModel.fetchlevel();
    _level
    ..clear()
    ..addAll(level);
  }

  Future<void> initlevel() async {
    await LevelModel.initlevel();
  }
  
  Future<void> updatelevel(double points) async {
    if(level.isNotEmpty){
      double curr_level = level[0].level ?? 0.0;
      level[0].level = points + curr_level;
      await level[0].updatelevel(level[0].level ?? 0.0);
    }
  }
}