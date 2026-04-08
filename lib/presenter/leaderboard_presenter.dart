import '../model/leaderboard_model.dart';
import '../model/level_model.dart';
import '../model/profile_model.dart';

final List<LevelModel> _level = [];

final List<ProfileModel> _profiles = [];

class LeaderboardPresenter {

  List<LevelModel> get level => _level;

  List<ProfileModel> get profiles => _profiles;

  Future<void> loadlevels() async {
    final level = await LeaderboardModel.fetchlevels();
    _level
    ..clear()
    ..addAll(level);
  }

  Future<void> loadprofile() async {
    final profiles = await LeaderboardModel.fetchUserData();
    _profiles
    ..clear()
    ..addAll(profiles);
  }
}