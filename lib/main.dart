import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'view/main_navigation.dart';
import 'view/login_screen.dart';
import 'model/notification_model.dart';
import 'package:flutter_dropdown_alert/dropdown_alert.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await NotificationModel.initialize();
  await NotificationModel.initializeFCM();
  runApp(const SleepApp());
}

class SleepApp extends StatelessWidget{
  const SleepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sleep App',
      builder: (context, child) => Stack(
    children: [
      child!,
      DropdownAlert(successBackground: Colors.lightBlue)]), 
      theme: ThemeData(
       colorScheme: ColorScheme.dark().copyWith(
        primary: Colors.lightBlue,
        secondary: Colors.lightBlue[100],
        onPrimary: Colors.black,
        onSecondary: Color(0xff555555)
       ),
       timePickerTheme: TimePickerThemeData(
        dayPeriodColor: Colors.lightBlue[100],
        hourMinuteColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return Colors.lightBlue;
          } else {
            return ThemeData.dark().colorScheme.surface;
          }
        }), 
        entryModeIconColor: Colors.lightBlue
       ),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(), 
      builder: (context, snapshot){
        if(snapshot.connectionState == ConnectionState.waiting){
          return const Scaffold(
            backgroundColor: Colors.purpleAccent,
            body: Center(
              child: Text(
                'Sleep Scrum Boys',
                style: TextStyle(
                  fontSize: 28,
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                ),
                ),
              ), 
            );
          }
        if (snapshot.hasData && snapshot.data != null) {
          return const MainNavigationScreen();
        }
        return const LoginScreen();
      },
    );
  }
}