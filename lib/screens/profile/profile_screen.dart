import 'package:cloud_firestore/cloud_firestore.dart'; // INDISPENSABLE
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

void _showEditDialog(BuildContext context) {
  final TextEditingController nameController = TextEditingController();
  final user = FirebaseAuth.instance.currentUser;

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Modifier le profil"),
      content: TextField(
        controller: nameController,
        decoration: const InputDecoration(labelText: "Nouveau nom"),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
        ElevatedButton(
          onPressed: () async {
            // Mise à jour dans Firestore
            await FirebaseFirestore.instance
                .collection('users')
                .doc(user?.uid)
                .set({'nom': nameController.text.trim()}, SetOptions(merge: true));
            
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Profil mis à jour !")),
            );
          },
          child: const Text("Enregistrer"),
        ),
      ],
    ),
  );
}
// ... imports
  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Mon Profil AlertEco")),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance.collection('users').doc(user?.uid).snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: CircularProgressIndicator());
          }

          var userData = snapshot.data!.data() as Map<String, dynamic>;

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.account_circle, size: 100, color: Colors.green),
                const SizedBox(height: 20),
                // AFFICHAGE DES INFOS
                Text("Prénom : ${userData['prenom'] ?? ''}", style: const TextStyle(fontSize: 18)),
                Text("Nom : ${userData['nom'] ?? ''}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("Âge : ${userData['age'] ?? ''} ans", style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 10),
                Text("Email : ${user?.email}", style: const TextStyle(color: Colors.grey)),
                // ... bouton de déconnexion et bouton modifier
                ElevatedButton(
              onPressed: () => _showEditDialog(context), // Appelle la boîte de dialogue
              child: const Text("Modifier mes informations"),
            ),
              ],
            ),
          );
        },
      ),
    );
  }
}