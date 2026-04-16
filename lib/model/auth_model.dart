import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthModel {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
  scopes: ['email'],
  );
  
  //Login Function
  Future<String?> login(String email, String password) async {
    try{
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    }
    catch(e){
      return e.toString();
    }
  }

  //Sign-in Function
  Future<String?> signup(String email, String password) async {
    try{
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      return null;
    }
    catch(e){
      return e.toString();
    }
  }

  //Signout Function
  Future<String?> signout() async {
    await _auth.signOut();
    await _googleSignIn.signOut();
    return null;
  }

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;
}