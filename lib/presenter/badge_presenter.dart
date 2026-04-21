import 'package:flutter_application_1/model/daily_model.dart';
import '../model/leaderboard_model.dart';
import '../model/level_model.dart';
import '../model/profile_model.dart';
import '../model/screen_time_model.dart';
import '../model/sleepRecord.dart';

final List<LevelModel> _level = [];

final List<ProfileModel> _profiles = [];

final List<ScreenTime> _time = [];

final List<DailyModel> _dailys = [];

final List<SleepRecord> _records = [];

class BadgePresenter {

  List<String> badges = ["Created an account"];

  List<String> images = ["images/created account.png"];

  List<LevelModel> get level => _level;

  List<ProfileModel> get profiles => _profiles;

  List<ScreenTime> get time => _time;

  List<DailyModel> get daily => _dailys;

  List<SleepRecord> get record => _records;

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

  Future<void> loaddaily() async {
    final daily = await DailyModel.fetchDailydata();
    _dailys
    ..clear()
    ..addAll(daily);
  }

  Future<void> loadtimes() async {
    final time = await ScreenTime.fetchUsage();
    _time
    ..clear()
    ..addAll(time);
  }

  Future<void> loadrecords() async {
    final record = await SleepRecord.fetchRecords();
    _records
    ..clear()
    ..addAll(record);
  }

  void rankcheck(){
    if(level.isNotEmpty){
    double rank = level[0].rank;
    if(rank >= 5){
      badges.add("Have a Rank of 5");
      images.add("images/image of 5.png");
    }
    if(rank >= 10){
      badges.add("Have a Rank of 10");
      images.add("images/the number 10.png");
    }
    if(rank >= 15){
      badges.add("Have a Rank of 15");
      images.add("images/the number 15.png");
    }
    if(rank >= 20){
      badges.add("Have a Rank of 20");
      images.add("images/the number 20.png");
    }
    if(rank >= 25){
      badges.add("Have a Rank of 25");
      images.add("images/the number 25.png");
    }
  }}

  void dailycheck(){
    if(daily.isNotEmpty){
    int dailys = daily.length;
    if(dailys >= 5){
      badges.add("Have 5 or more Daily Entries");
      images.add("images/image of 5.png");
    }
    if(dailys >= 10){
      badges.add("Have 10 or more Daily Entries");
      images.add("images/the number 10.png");
    }
    if(dailys >= 15){
      badges.add("Have 15 or more Daily Entries");
      images.add("images/the number 15.png");
    }
    if(dailys >= 20){
      badges.add("Have 20 or more Daily Entries");
      images.add("images/the number 20.png");
    }
    if(dailys >= 25){
      badges.add("Have 25 or more Daily Entries");
      images.add("images/the number 25.png");
    }
  }}

  void recordcheck(){
    if(record.isNotEmpty){
    int records = record.length;
    if(records >= 5){
      badges.add("Have 5 or more Diary Entries");
      images.add("images/image of 5.png");
    }
    if(records >= 10){
      badges.add("Have 10 or more Diary Entries");
      images.add("images/the number 10.png");
    }
    if(records >= 15){
      badges.add("Have 15 or more Diary Entries");
      images.add("images/the number 15.png");
    }
    if(records >= 20){
      badges.add("Have 20 or more Diary Entries");
      images.add("images/the number 20.png");
    }
    if(records >= 25){
      badges.add("Have 25 or more Diary Entries");
      images.add("images/the number 25.png");
    }
  }}

  void screencheck(){
    if(time.isNotEmpty){
    int times = time.length;
    if(times >= 10){
      badges.add("Record 10 or more Screen Times");
      images.add("images/the number 10.png");
    }
    if(times >= 20){
      badges.add("Record 20 or more Screen Times");
      images.add("images/the number 20.png");
    }
    if(times >= 30){
      badges.add("Record 30 or more Screen Times");
      images.add("images/the number 30.png");
    }
    if(times >= 40){
      badges.add("Record 40 or more Screen Times");
      images.add("images/the number 40.png");
    }
    if(times >= 50){
      badges.add("Record 50 or more Screen Times");
      images.add("images/the number 50.png");
    }
  }}
}