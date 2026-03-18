import '../model/auth_model.dart';
//Au
class AuthPresenter {
  final AuthModel _model = AuthModel();

  //Gets the Email and Password for Login
  Future<String?> login(String email, String password){
    return _model.login(email, password);
  }

  //Gets the Email and Password for Sign-Up
  Future<String?> signUp(String email, String password){
    return _model.signup(email, password);
  }

  Future<void> logout() => _model.signout();

  Stream authStateChanges() => _model.authStateChanges();

  String? getCurrentUserEmail() => _model.currentUser?.email;

}