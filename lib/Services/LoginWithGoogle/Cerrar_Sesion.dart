import 'package:firebase_auth/firebase_auth.dart';

Future<void> signOutGoogle() async {
  return await FirebaseAuth.instance.signOut();
}