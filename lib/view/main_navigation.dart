import 'package:flutter/material.dart';
import 'profile_screen.dart';
import '../home_screen.dart';
import 'sleep_tip_view.dart';

class MainNavigationScreen extends StatefulWidget{
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen>{
  int _selectedIndex = 0;

  void _onItemTapped(int index){
    setState(() {
       if (_selectedIndex == index && index == 1) { 
      }
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context){

    final List<Widget> screens = [
    HomeScreen(),
    TipView(),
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
            icon: Icon(Icons.headphones),
            label: 'Tip Videos'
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