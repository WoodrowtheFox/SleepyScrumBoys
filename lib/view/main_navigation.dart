import 'package:flutter/material.dart';
import 'package:flutter_application_1/view/calendar_screen.dart';
import 'package:flutter_application_1/view/badge_view.dart';
import 'profile_screen.dart';
import '../home_screen.dart';
import 'sleepRecord_view.dart';
import 'daily_view.dart';
import 'screen_time_view.dart';
import 'sleep_tip_view.dart';
import 'leaderboard_view.dart';
import 'caffeineView.dart';

class MainNavigationScreen extends StatefulWidget{
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>{
  int _selectedIndex = 0;
  static int _refreshCounter = 0;

  void _onItemTapped(int index){
    setState(() {
       if (_selectedIndex == index && index == 1) { 
        _refreshCounter++; 
      }
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context){

    final List<Widget> screens = [
    HomeScreen(),
    CalendarScreen(),
    SleepRecordView(key: ValueKey('$_refreshCounter')),
    DailyView(),
    CaffeineEntryScreen(),
    ScreenTimeView(),
    TipView(),
    LeaderboardView(),
    BadgeView(),
    ProfileScreen(),
  ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.calendar_month),
            label: 'Calendar',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list),
            label: 'Sleep Records'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant),
            label: 'Dailys'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.emoji_food_beverage),
            label: 'Caffiene Test'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.remove_red_eye),
            label: 'Screen Time'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.headphones),
            label: 'Tip Videos'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.leaderboard),
            label: 'Sleep Leaderboard'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.badge),
            label: 'Badges'
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'User Profile'
          ),
        ],
      ),
    );
  }
}