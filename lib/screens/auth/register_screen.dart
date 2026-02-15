import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController nomController = TextEditingController();
  final TextEditingController prenomController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  
  final AuthService _auth = AuthService();
  bool _isLoading = false;

  void _handleRegister() async {
    if (emailController.text.isEmpty || 
        passwordController.text.isEmpty ||
        nomController.text.isEmpty ||
        prenomController.text.isEmpty ||
        ageController.text.isEmpty) {
      _showErrorDialog('Erreur', 'Veuillez remplir tous les champs');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final userCredential = await _auth.register(
        emailController.text.trim(), 
        passwordController.text.trim()
      );

      if (userCredential != null && mounted) {
        // Sauvegarde dans Firestore
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set({
              'nom': nomController.text.trim(),
              'prenom': prenomController.text.trim(),
              'age': ageController.text.trim(),
              'email': emailController.text.trim(),
              'createdAt': DateTime.now(),
            });
        
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        _showErrorDialog('Erreur d\'inscription', e.toString());
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          )
        ],
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    nomController.dispose();
    prenomController.dispose();
    ageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Inscription")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nomController, 
              decoration: const InputDecoration(labelText: "Nom"),
              enabled: !_isLoading,
            ),
            TextField(
              controller: prenomController, 
              decoration: const InputDecoration(labelText: "Prénom"),
              enabled: !_isLoading,
            ),
            TextField(
              controller: ageController, 
              decoration: const InputDecoration(labelText: "Âge"), 
              keyboardType: TextInputType.number,
              enabled: !_isLoading,
            ),
            TextField(
              controller: emailController, 
              decoration: const InputDecoration(labelText: "Email"),
              enabled: !_isLoading,
            ),
            TextField(
              controller: passwordController, 
              decoration: const InputDecoration(labelText: "Mot de passe"), 
              obscureText: true,
              enabled: !_isLoading,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _handleRegister,
              child: _isLoading 
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text("S'inscrire"),
            ),
          ],
        ),
      ),
    );
  }
}