import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb; // Nécessaire pour détecter le Web
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/profile/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    if (kIsWeb) {
      // Configuration spécifique pour le WEB
      // Vous devez copier ces valeurs depuis votre console Firebase (Paramètres du projet > Applications Web)
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyAVFBlHa-fVvFZfVxro4s0eKD2b8mWVDU4",
          authDomain: "alerteco-2a266.firebaseapp.com",
          projectId: "alerteco-2a266",
          storageBucket: "alerteco-2a266.firebasestorage.app",
          messagingSenderId: "390130742615",
          appId: "1:390130742615:web:b26e7c7dbf88c22a043a12",
          measurementId: "G-EFV87TG0LY"
        ),
      );
    } else {
      // Initialisation standard pour Android/iOS
      await Firebase.initializeApp();
    }
    print("Firebase initialisé avec succès !");
  } catch (e) {
    print("Erreur Firebase : $e");
  }

  runApp(
    ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AlertEco', // Nom officiel du projet [cite: 2]
      theme: ThemeData(
        primarySwatch: Colors.green,
        useMaterial3: true, // Recommandé pour une interface moderne [cite: 49]
      ),
      home: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          // Si connecté -> Profil, sinon -> Connexion [cite: 6, 8]
          return auth.isAuthenticated ? const ProfileScreen() : LoginScreen();
        },
      ),
    );
  }
}