import 'package:firebase_auth/firebase_auth.dart';
import '../contract/services.dart';

class FirebaseAuthService implements AuthService{
  final FirebaseAuth _auth;

  FirebaseAuthService({FirebaseAuth? auth})
      : _auth = auth ?? FirebaseAuth.instance;


  @override
  Future<void> signIn(String email, String password) async {
    try{
      await _auth.signInWithEmailAndPassword(
        email: email.trim(), 
        password: password
        );
    }
    on FirebaseAuthException catch(e) {
      throw AuthFailure(e.message ?? e.code);
    }
  }
  @override
  Future<void> signOut() async{
    await _auth.signOut();
  }

  @override
Future<void> register(String email, String password) async {
  try {
    await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  } on FirebaseAuthException catch (e) {
    throw AuthFailure(e.message ?? e.code);
  }
}
  @override
  String? get currentEmail => _auth.currentUser?.email;
}