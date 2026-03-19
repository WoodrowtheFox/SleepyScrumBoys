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

  @override
  void initState(){
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    await _profilePresenter.loadProfile();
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
          TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Update Name?'),
            ),
          Text('Age: ' + _profilePresenter.getage().toString()),
          TextField(
              controller: age,
              decoration: const InputDecoration(labelText: 'Update Age?'),
            ),
          Text('Weight: ' + _profilePresenter.getweight().toString()),
          TextField(
              controller: weight,
              decoration: const InputDecoration(labelText: 'Update Weight?'),
            ),
          Text('Height: ' + _profilePresenter.getheight().toString()),
          TextField(
              controller: height,
              decoration: const InputDecoration(labelText: 'Update Height?'),
            ),
          TextButton(
              onPressed: (){
                setState(() {
                  _profilePresenter.updatename(name.text.toString());
                  _profilePresenter.updateage(age.text.toString());
                  _profilePresenter.updateweight(weight.text.toString());
                  _profilePresenter.updateheight(height.text.toString());
                });
              },
              child: const Text('Update Features'),
              ),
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