import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // État de l'utilisateur en temps réel
  Stream<User?> get user => _auth.authStateChanges();

  // Inscription
  Future<UserCredential?> register(String email, String password) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        throw Exception('Email et mot de passe ne peuvent pas être vides');
      }
      return await _auth.createUserWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      print('Erreur d\'inscription: ${e.message}');
      rethrow;
    }
  }

  // Connexion
  Future<UserCredential?> login(String email, String password) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        throw Exception('Email et mot de passe ne peuvent pas être vides');
      }
      return await _auth.signInWithEmailAndPassword(email: email, password: password);
    } on FirebaseAuthException catch (e) {
      print('Erreur de connexion: ${e.message}');
      rethrow;
    }
  }

  // Récupération de mot de passe
  Future<void> resetPassword(String email) async {
    try {
      if (email.isEmpty) {
        throw Exception('Email ne peut pas être vide');
      }
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      print('Erreur de réinitialisation: ${e.message}');
      rethrow;
    }
  }

  // Déconnexion
  Future<void> logout() async {
    await _auth.signOut();
  }
}