import 'package:flutter/material.dart';
import '../presenter/auth_presenter.dart';
import '../presenter/profile_presenter.dart';
import 'login_screen.dart';
import '../presenter/level_presenter.dart';

final AuthPresenter _presenter = AuthPresenter();
final ProfilePresenter _profilePresenter = ProfilePresenter();
final LevelPresenter _levelPresenter = LevelPresenter();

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

  bool _isLoading = false;

  String name_var = '';
  String age_var = '';
  String weight_var = '';
  String height_var = '';
  double level_var = 0;
  double rank_var = 0;
  double points_to_next = 0;

  @override
  void initState(){
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      await _profilePresenter.loadProfile();
      await _levelPresenter.loadlevels();
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          name_var = _profilePresenter.getname();
          age_var = _profilePresenter.getage();
          weight_var = _profilePresenter.getweight();
          height_var = _profilePresenter.getheight();
          if(_levelPresenter.level.isNotEmpty){
            level_var = _levelPresenter.level[0].level ?? 0.0;
            rank_var = _levelPresenter.level[0].rank;
            points_to_next = level_var - (rank_var * 1000);
          }

          name.text = name_var;
          age.text = age_var;
          weight.text = weight_var;
          height.text = height_var;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context){
    final email = _presenter.getCurrentUserEmail() ?? 'Unknown User';

    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, $name_var -> Current Rank $rank_var',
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
          Text('Points to next Rank: $points_to_next',
          style: TextStyle(
          fontSize: 24.0, 
          fontWeight: FontWeight.bold,)),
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
          TextButton(
              onPressed: () async {
                await _levelPresenter.loadlevels();
                setState(() {
                  if(_levelPresenter.level.isNotEmpty){
                    level_var = _levelPresenter.level[0].level ?? 0.0;
                    rank_var = _levelPresenter.level[0].rank;
                    points_to_next = level_var - (rank_var * 1000);
                  }
                });
              },
              child: const Text('Update Level'),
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