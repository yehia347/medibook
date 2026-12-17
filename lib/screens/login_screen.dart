import 'dart:math';

import 'package:flutter/material.dart';
import '../contract/keys.dart';
import '../contract/service_scope.dart';
import '../contract/services.dart';
import 'doctors_screen.dart';

class LoginScreen extends StatefulWidget{
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _loginScreenState();

}

class _loginScreenState extends State<LoginScreen>{
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _error;
  bool _loading = false;

  @override
  void dispose(){
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
  Future<void> _submit({required bool isRegister}) async {
    setState(() {
      _error = null;
      _loading = true;
    });

    try {
      final auth = ServiceScope.of(context).auth;
      final email = _emailController.text.trim();
      final password = _passwordController.text;

      if (isRegister) {
        await auth.register(email, password);
      } else {
        await auth.signIn(email, password);
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const DoctorsScreen()),
      );
    } on AuthFailure catch (e) {
      if (!mounted) return;
      setState(() => _error = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = e.toString());
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build (BuildContext context){
    return Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.local_hospital,
                size:64,
                color: Color(0xFF00897B),
              ),
              const SizedBox(height: 12,),
              const Text(
                'MediBook',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)
              ),
              const SizedBox(height: 4),
              const Text(
                'Student ID: 22P0224',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: Color(0xFF757575))
              ),
              const SizedBox(height: 32),
              TextField(
                key:K.email,
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email', 
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                key:K.password,
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password', 
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                key: K.signIn,
                onPressed: _loading? null :() => _submit(isRegister: false ),
                child: _loading ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ):const Text("Sign in"),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                key: K.register,
                onPressed: _loading? null :() => _submit(isRegister: true ),
                child: const Text('Create Account')
              ),
              if(_error !=null)...[
                const SizedBox(height:12),
                Text (
                  _error!,
                  key: K.loginError,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red, fontSize: 14),
                  )
              ]
            ],
          )
        ),
      ))
    );
  }
}