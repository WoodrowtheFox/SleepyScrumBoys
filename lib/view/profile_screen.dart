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
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>{
  final name = TextEditingController();
  final age = TextEditingController();
  final height = TextEditingController();
  final weight = TextEditingController();

  String name_var = '';
  String age_var = '';
  String weight_var = '';
  String height_var = '';

  @override
  void initState(){
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    await _profilePresenter.loadProfile();
    setState(() {
    name_var = _profilePresenter.getname();
    age_var = _profilePresenter.getage();
    weight_var = _profilePresenter.getweight();
    height_var = _profilePresenter.getheight();

    name.text = name_var;
    age.text = age_var;
    weight.text = weight_var;
    height.text = height_var;
  });
  }

  @override
  Widget build(BuildContext context){
    final email = _presenter.getCurrentUserEmail() ?? 'Unknown User';

    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, $name_var',
          style: TextStyle(
          fontSize: 24.0, 
          fontWeight: FontWeight.bold,)
        ),
        automaticallyImplyLeading: false,
    ),
    body: Padding(
      padding: const EdgeInsets.all(24.0),
      child: ListView(
        children: [
          TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Update Name?'),
            ),
          Text('Age: $age_var',
          style: TextStyle(
          fontSize: 24.0, 
          fontWeight: FontWeight.bold,)),
          TextField(
              controller: age,
              decoration: const InputDecoration(labelText: 'Update Age?'),
            ),
          Text('Weight: $weight_var',
          style: TextStyle(
          fontSize: 24.0, 
          fontWeight: FontWeight.bold,)),
          TextField(
              controller: weight,
              decoration: const InputDecoration(labelText: 'Update Weight?'),
            ),
          Text('Height: $height_var',
          style: TextStyle(
          fontSize: 24.0, 
          fontWeight: FontWeight.bold,)),
          TextField(
              controller: height,
              decoration: const InputDecoration(labelText: 'Update Height?'),
            ),
          TextButton(
              onPressed: () async {
                await _profilePresenter.updateProfile(name.text.trim(), age.text.trim(), weight.text.trim(), height.text.trim());
                setState(() {
                  name_var = _profilePresenter.getname();
                  age_var = _profilePresenter.getage();
                  weight_var = _profilePresenter.getweight();
                  height_var = _profilePresenter.getheight();
                });
              },
              child: const Text('Update Features'),
              ),
            CircleAvatar(
            radius: 50,
            backgroundColor: Theme.of(context).colorScheme.primary,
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