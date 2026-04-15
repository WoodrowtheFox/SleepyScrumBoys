import 'package:flutter/material.dart';
import '../presenter/auth_presenter.dart';
import '../presenter/profile_presenter.dart';
import 'login_screen.dart';
import '../presenter/level_presenter.dart';
import 'package:flutter/src/painting/image_provider.dart';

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
  final url_cont = TextEditingController();

  bool _isLoading = true;

  String name_var = '';
  String age_var = '';
  String weight_var = '';
  String height_var = '';

  String url = '';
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
          url = _profilePresenter.geturl();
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

  void showlevel(){
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Points to Next Level'),
            content: Text('$points_to_next'),
            actions: [
              TextButton (
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Close')
              )
            ]
          );
        }      
      );
  }

  void updateage(){
    age.clear();
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Change Age?'),
            content: TextField(
              controller: age,
              decoration: const InputDecoration(
                labelText: 'What is your age?',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await _profilePresenter.updateProfile(name.text.trim(), age.text.trim(), weight.text.trim(), height.text.trim());
                  Navigator.of(context).pop();
                  setState(() {
                    name_var = _profilePresenter.getname();
                    age_var = _profilePresenter.getage();
                    weight_var = _profilePresenter.getweight();
                    height_var = _profilePresenter.getheight();
                  });
                },
                child: Text('Update'),
              ),
              TextButton (
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Close')
              )
            ]
          );
        }      
      );
  }

  void updatename(){
    name.clear();
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Change name?'),
            content: TextField(
              controller: name,
              decoration: const InputDecoration(
                labelText: 'What is your name?',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await _profilePresenter.updateProfile(name.text.trim(), age.text.trim(), weight.text.trim(), height.text.trim());
                  Navigator.of(context).pop();
                  setState(() {
                    name_var = _profilePresenter.getname();
                    age_var = _profilePresenter.getage();
                    weight_var = _profilePresenter.getweight();
                    height_var = _profilePresenter.getheight();
                  });
                },
                child: Text('Update'),
              ),
              TextButton (
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Close')
              )
            ]
          );
        }      
      );
  }

  void updateweight(){
    weight.clear();
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Change Weight?'),
            content: TextField(
              controller: weight,
              decoration: const InputDecoration(
                labelText: 'What is your weight?',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await _profilePresenter.updateProfile(name.text.trim(), age.text.trim(), weight.text.trim(), height.text.trim());
                  Navigator.of(context).pop();
                  setState(() {
                    name_var = _profilePresenter.getname();
                    age_var = _profilePresenter.getage();
                    weight_var = _profilePresenter.getweight();
                    height_var = _profilePresenter.getheight();
                  });
                },
                child: Text('Update'),
              ),
              TextButton (
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Close')
              )
            ]
          );
        }      
      );
  }

  void updateheight(){
    height.clear();
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Change Height?'),
            content: TextField(
              controller: height,
              decoration: const InputDecoration(
                labelText: 'What is your height?',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await _profilePresenter.updateProfile(name.text.trim(), age.text.trim(), weight.text.trim(), height.text.trim());
                  Navigator.of(context).pop();
                  setState(() {
                    name_var = _profilePresenter.getname();
                    age_var = _profilePresenter.getage();
                    weight_var = _profilePresenter.getweight();
                    height_var = _profilePresenter.getheight();
                  });
                },
                child: Text('Update'),
              ),
              TextButton (
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Close')
              )
            ]
          );
        }      
      );
  }

  void updateprofilepicture(){
    url_cont.clear();
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Update Profile Picture'),
            content: TextField(
              controller: url_cont,
              decoration: const InputDecoration(
                labelText: 'Use copy image address or copy image link for your image',
              ),
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await _profilePresenter.updateimage(url_cont.text.trim());
                  Navigator.of(context).pop();
                  setState(() {
                    url = url_cont.text.trim();
                  });
                },
                child: Text('Update'),
              ),
              TextButton (
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text('Close')
              )
            ]
          );
        }      
      );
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
        CircleAvatar(
            backgroundImage: NetworkImage(url),
            radius: 50,
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        const SizedBox(height: 15),
        ElevatedButton.icon(
            onPressed: () => updateprofilepicture(),
            icon: const Icon(Icons.picture_in_picture),
            label: Text('Change Profile Picture'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              foregroundColor: Colors.black,
              backgroundColor: Theme.of(context).colorScheme.primary,
              ),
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
          const SizedBox(height: 15),
          ElevatedButton.icon(
            onPressed: () => showlevel(),
            icon: const Icon(Icons.numbers),
            label: Text('Current Rank $rank_var'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              foregroundColor: Colors.black,
              backgroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
          const SizedBox(height: 15),
          ElevatedButton.icon(
            onPressed: () => updatename(),
            icon: const Icon(Icons.edit_attributes),
            label: Text('Your name: $name_var'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              foregroundColor: Colors.black,
              backgroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
          const SizedBox(height: 15),
          ElevatedButton.icon(
            onPressed: () => updateage(),
            icon: const Icon(Icons.numbers),
            label: Text('Age: $age_var'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              foregroundColor: Colors.black,
              backgroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
          const SizedBox(height: 15),
          ElevatedButton.icon(
            onPressed: () => updateweight(),
            icon: const Icon(Icons.scale),
            label: Text('Weight: $weight_var'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              foregroundColor: Colors.black,
              backgroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
          const SizedBox(height: 15),
          ElevatedButton.icon(
            onPressed: () => updateheight(),
            icon: const Icon(Icons.insert_chart),
            label: Text('Height: $height_var'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              foregroundColor: Colors.black,
              backgroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
          const SizedBox(height: 15),
          ElevatedButton.icon(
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
            icon: const Icon(Icons.reviews),
            label: Text('Update Level'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              foregroundColor: Colors.black,
              backgroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
          const SizedBox(height: 15),
          ElevatedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
              foregroundColor: Colors.black,
              backgroundColor: Theme.of(context).colorScheme.primary,
              ),
            ),
        ],
      ),
    ),
    );
  }
}