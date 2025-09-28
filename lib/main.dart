import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:pay_nic/Screens/Screen_ReunionesVirtuales.dart';
import 'package:pay_nic/Screens/screen_chat_ia.dart';
import 'package:pay_nic/Screens/screen_perfil_fixed.dart';
import 'package:pay_nic/firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar Firebase de forma segura
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    print('Firebase initialized successfully');
    // Sign-in anónimo para habilitar Firestore/Storage en web si no hay usuario
    final auth = FirebaseAuth.instance;
    if (auth.currentUser == null) {
      await auth.signInAnonymously();
    }
  } catch (e) {
    print('Error initializing Firebase: $e');
    // Continuar sin Firebase si hay error
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PayNic',
      initialRoute: '/',
      routes: {
        '/': (context) => const RuedaNegociosScreen(),
        '/perfil': (context) => const ScreenPerfilFixed(),
      },
    );
  }
}