import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';
import '../screens/notification_detail_screen.dart';
import '../services/notification_service.dart';
import 'login_page.dart';
import 'profile_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkSession();
  }

  Future<Widget> _resolveBasePage() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const LoginPage();
    }

    final saved = await Mahasiswa.loadFromLocal(user.uid);
    final nama = (user.displayName != null && user.displayName!.trim().isNotEmpty)
        ? user.displayName!.trim()
        : (saved?.nama != null && saved!.nama != '-'
            ? saved.nama
            : (user.email?.split('@').first ?? 'Mahasiswa'));

    final mahasiswa = Mahasiswa(
      uid: user.uid,
      nama: nama,
      nim: saved?.nim ?? '-',
      prodi: saved?.prodi ?? '-',
      semester: saved?.semester ?? '-',
      email: user.email ?? saved?.email ?? '-',
    );

    return ProfilePage(mahasiswa: mahasiswa);
  }

  Future<void> _checkSession() async {
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final basePage = await _resolveBasePage();
    if (!mounted) return;

    final initialMessage =
        await NotificationService.instance.consumeInitialMessage();
    if (!mounted) return;

    if (initialMessage != null) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => basePage),
        (route) => false,
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => NotificationDetailScreen.fromRemoteMessage(initialMessage),
        ),
      );
      return;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => basePage),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.school,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Profil Mahasiswa',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Autentikasi & Notifikasi',
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}