import 'package:flutter/material.dart';
import '../presenter/auth_presenter.dart';
import 'main_navigation.dart';
import 'signup_screen.dart';
import 'package:flutter_application_1/presenter/level_presenter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../presenter/profile_presenter.dart';


class LoginScreen extends StatefulWidget{
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>{
  final _levelpresenter = LevelPresenter();
  final _profilepresenter = ProfilePresenter();

  final GoogleSignIn _googleSignIn = GoogleSignIn(
  scopes: ['email'],
  );

  final _emailcontroller = TextEditingController();
  final _passwordcontroller = TextEditingController();
  final _presenter = AuthPresenter();

  String? _errorMessage;

  @override
  void dispose() {
    _emailcontroller.dispose();
    _passwordcontroller.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    final error = await _presenter.login(
      _emailcontroller.text.trim(),
      _passwordcontroller.text.trim(),
    );
    if (!mounted) return;

    if(error != null) {
      setState(() => _errorMessage = error);
    } else {
      if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()), 
        );
    }}
  }

  Future<UserCredential?> signInWithGoogle() async {
  try {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null; // user cancelled

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final OAuthCredential credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final UserCredential userCredential =
        await FirebaseAuth.instance.signInWithCredential(credential);
    
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainNavigationScreen()),
      );
    }
    
    return userCredential;

  } catch (e) {}
}

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sleep Login'),
        automaticallyImplyLeading: false,
        ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            if(_errorMessage != null)
              Text(_errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.primary)),
            TextField(
              controller: _emailcontroller,
              decoration: const InputDecoration(labelText: 'Enter Email'),
            ),

            TextField(
              controller: _passwordcontroller,
              decoration: const InputDecoration(labelText: 'Password'),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(onPressed: _handleLogin, icon: const Icon(Icons.upload), label: const Text('Login with Email and Password'), style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
              ),),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () async {
                await signInWithGoogle();
                await _profilepresenter.addProfile(' ', ' ', ' ', ' ');
                await _levelpresenter.initlevel();}, 
              icon: const Icon(Icons.android_rounded),
              label: const Text('Sign in with Google'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
              ),
              ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: (){
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SignupScreen()),
                  );
              }, 
              icon: const Icon(Icons.person), 
              label: const Text('Dont have an Account? Sign Up'), 
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
              ),),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: () async {
                await FirebaseAuth.instance.sendPasswordResetEmail(email: _emailcontroller.text.trim());
              }, 
              icon: const Icon(Icons.question_mark), 
              label: const Text('Forgot Password? Send a Password Reset Email'), 
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                minimumSize: const Size.fromHeight(50),
              ),),
          ],
        ),
      ),
    );
  }
}