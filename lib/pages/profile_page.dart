import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';
import '../services/notification_service.dart';
import '../widgets/fcm_token_card.dart';
import 'edit_profile_page.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  final Mahasiswa mahasiswa;

  const ProfilePage({super.key, required this.mahasiswa});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Mahasiswa _mahasiswa;

  @override
  void initState() {
    super.initState();
    _mahasiswa = widget.mahasiswa;
  }

  Future<void> _bukaEditProfil() async {
    final hasil = await Navigator.push<Mahasiswa>(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfilePage(mahasiswa: _mahasiswa),
      ),
    );

    if (hasil != null && mounted) {
      setState(() => _mahasiswa = hasil);
    }
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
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
            onPressed: _bukaEditProfil,
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Profil',
          ),
          IconButton(
            onPressed: _logout,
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
                  _mahasiswa.nama,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  _mahasiswa.email,
                  style: const TextStyle(color: Colors.grey),
                ),
                const Divider(height: 32),
                ListTile(
                  leading: const Icon(Icons.badge),
                  title: const Text('NIM'),
                  subtitle: Text(_mahasiswa.nim),
                ),
                ListTile(
                  leading: const Icon(Icons.book),
                  title: const Text('Program Studi'),
                  subtitle: Text(_mahasiswa.prodi),
                ),
                ListTile(
                  leading: const Icon(Icons.timeline),
                  title: const Text('Semester'),
                  subtitle: Text(_mahasiswa.semester),
                ),
                ListTile(
                  leading: const Icon(Icons.vpn_key),
                  title: const Text('Firebase UID'),
                  subtitle: Text(_mahasiswa.uid),
                ),
                StreamBuilder<String?>(
                  stream: NotificationService.instance.tokenStream,
                  initialData: NotificationService.instance.latestToken,
                  builder: (context, snapshot) {
                    return FcmTokenCard(token: snapshot.data);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}