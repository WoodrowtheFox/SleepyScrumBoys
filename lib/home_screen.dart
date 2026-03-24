import 'package:flutter/material.dart';
import '../presenter/sleepRecord_presenter.dart';
import '../presenter/profile_presenter.dart';

class HomeScreen extends StatelessWidget{
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: Column(
          children: [
            SizedBox(height: 50),
            Align(
              alignment: Alignment.topCenter,
              child: Text('Bedtime: ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 40))
            ),
            Text('time placeholder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 40)),
            SizedBox(height: 300),
            Text('hi')
          ]
        )
      )
    );
  }
}