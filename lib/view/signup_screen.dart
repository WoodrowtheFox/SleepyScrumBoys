import 'package:flutter/material.dart';
import '../presenter/auth_presenter.dart';
import 'login_screen.dart';
import 'main_navigation.dart';

class SignupScreen extends StatefulWidget{
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _emailcontroller = TextEditingController();
  final _passwordcontroller = TextEditingController();
  final _confirmPasswordcontroller = TextEditingController();
  final _presenter = AuthPresenter();

  String? _errorMessage;

  void _handleSignup() async {
    final password = _passwordcontroller.text.trim();
    final confirmPassword = _confirmPasswordcontroller.text.trim();

    if (password != confirmPassword){
      setState(() => _errorMessage = "Passwords do not match.");
      return;
    }
    final error = await _presenter.signUp(
      _emailcontroller.text.trim(), password,);
    if (error != null)
  }
}