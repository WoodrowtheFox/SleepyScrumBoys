import 'package:flutter/material.dart';
import '../presenter/auth_presenter.dart';
import '../presenter/profile_presenter.dart';
import 'login_screen.dart';

final AuthPresenter _presenter = AuthPresenter();
final ProfilePresenter _profilePresenter = ProfilePresenter();

void _logout(BuildContext context) async {
  await _presenter.logout();
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => const LoginScreen()),
    (_) => false,
  );
}

class ProfileScreen extends StatefulWidget{
  const ProfileScreen({super.key});

  @override
  State<LoginScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<LoginScreen>{
  final name = new TextEditingController();
  final age = new TextEditingController();
  final height = new TextEditingController();
  final weight = new TextEditingController();

  void setName(String name){
    setState(() {
      _profilePresenter.updatename(name);
    });
  }

  void setAge(int age){
    setState(() {
      _profilePresenter.updateage(age);
    });
  }

  void setWeight(int weight){
    setState(() {
      _profilePresenter.updateweight(weight);
    });
  }

  void setHeight(int height){
    setState(() {
      _profilePresenter.updateheight(height);
    });
  }

  @override
  Widget build(BuildContext context){
    final email = _presenter.getCurrentUserEmail() ?? 'Unknown User';

    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, ' + _profilePresenter.getname()),
        automaticallyImplyLeading: false,
    ),
    body: Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('Age: ' + _profilePresenter.getage().toString()),
          Text('Weight: ' + _profilePresenter.getweight().toString()),
          Text('Height: ' + _profilePresenter.getheight().toString()),
          const CircleAvatar(
            radius: 50,
            backgroundColor: Colors.purple,
            child: Icon(Icons.person, size: 50, color: Colors.white,),
          ),
        const SizedBox(height: 24),
        Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12)
          ),
          child: ListTile(
            leading: const Icon(Icons.email),
            title: const Text('Email'),
            subtitle: Text(email),
          ),
          ),
          const SizedBox(height: 40),
          ElevatedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              backgroundColor: Colors.redAccent,
              ),
            ),
        ],
      ),
    ),
    );
  }
}