import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/mahasiswa.dart';

class EditProfilePage extends StatefulWidget {
  final Mahasiswa mahasiswa;

  const EditProfilePage({super.key, required this.mahasiswa});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _nimController;
  late final TextEditingController _prodiController;
  late final TextEditingController _semesterController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _namaController = TextEditingController(
      text: widget.mahasiswa.nama == '-' ? '' : widget.mahasiswa.nama,
    );
    _nimController = TextEditingController(
      text: widget.mahasiswa.nim == '-' ? '' : widget.mahasiswa.nim,
    );
    _prodiController = TextEditingController(
      text: widget.mahasiswa.prodi == '-' ? '' : widget.mahasiswa.prodi,
    );
    _semesterController = TextEditingController(
      text: widget.mahasiswa.semester == '-' ? '' : widget.mahasiswa.semester,
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _prodiController.dispose();
    _semesterController.dispose();
    super.dispose();
  }

  Future<void> _simpanProfil() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final namaBaru = _namaController.text.trim();
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null) {
        await currentUser.updateDisplayName(namaBaru);
      }

      final updatedMahasiswa = Mahasiswa(
        uid: widget.mahasiswa.uid,
        nama: namaBaru,
        nim: _nimController.text.trim(),
        prodi: _prodiController.text.trim(),
        semester: _semesterController.text.trim(),
        email: currentUser?.email ?? widget.mahasiswa.email,
      );

      await updatedMahasiswa.saveToLocal();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui')),
      );
      Navigator.pop(context, updatedMahasiswa);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan profil: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profil Mahasiswa'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _namaController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
                        ? 'Nama lengkap wajib diisi'
                        : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nimController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'NIM',
                  prefixIcon: Icon(Icons.badge),
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
                        ? 'NIM wajib diisi'
                        : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _prodiController,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Program Studi',
                  prefixIcon: Icon(Icons.book),
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
                        ? 'Program studi wajib diisi'
                        : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _semesterController,
                keyboardType: TextInputType.number,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _isSaving ? null : _simpanProfil(),
                decoration: const InputDecoration(
                  labelText: 'Semester',
                  prefixIcon: Icon(Icons.timeline),
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    (value == null || value.trim().isEmpty)
                        ? 'Semester wajib diisi'
                        : null,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _isSaving ? null : _simpanProfil,
                icon: _isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save),
                label: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(_isSaving ? 'Menyimpan...' : 'Simpan Perubahan'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}