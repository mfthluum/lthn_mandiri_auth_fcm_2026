import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/mahasiswa.dart';
import 'login_page.dart';

class ProfilePage extends StatelessWidget {
  final Mahasiswa mahasiswa;

  const ProfilePage({super.key, required this.mahasiswa});

  Future<void> _logout(BuildContext context) async {
    await GoogleSignIn.instance.signOut();
    await FirebaseAuth.instance.signOut();
    if (!context.mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Mahasiswa'),
        actions: [
          IconButton(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Card(
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 40,
                  child: Icon(Icons.school, size: 40),
                ),
                const SizedBox(height: 16),
                Text(
                  mahasiswa.nama,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  mahasiswa.email,
                  style: const TextStyle(color: Colors.grey),
                ),
                const Divider(height: 32),
                ListTile(
                  leading: const Icon(Icons.badge),
                  title: const Text('NIM'),
                  subtitle: Text(mahasiswa.nim),
                ),
                ListTile(
                  leading: const Icon(Icons.book),
                  title: const Text('Program Studi'),
                  subtitle: Text(mahasiswa.prodi),
                ),
                ListTile(
                  leading: const Icon(Icons.timeline),
                  title: const Text('Semester'),
                  subtitle: Text(mahasiswa.semester),
                ),
                ListTile(
                  leading: const Icon(Icons.vpn_key),
                  title: const Text('Firebase UID'),
                  subtitle: Text(mahasiswa.uid),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}