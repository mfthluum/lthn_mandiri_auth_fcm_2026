import 'package:shared_preferences/shared_preferences.dart';

class Mahasiswa {
  final String uid;
  final String nama;
  final String nim;
  final String prodi;
  final String semester;
  final String email;

  Mahasiswa({
    required this.uid,
    required this.nama,
    required this.nim,
    required this.prodi,
    required this.semester,
    required this.email,
  });

  Future<void> saveToLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mhs_${uid}_nama', nama);
    await prefs.setString('mhs_${uid}_nim', nim);
    await prefs.setString('mhs_${uid}_prodi', prodi);
    await prefs.setString('mhs_${uid}_semester', semester);
    await prefs.setString('mhs_${uid}_email', email);
  }

  static Future<Mahasiswa?> loadFromLocal(String uid) async {
    final prefs = await SharedPreferences.getInstance();
    final nim = prefs.getString('mhs_${uid}_nim');
    final prodi = prefs.getString('mhs_${uid}_prodi');
    final semester = prefs.getString('mhs_${uid}_semester');

    if (nim == null && prodi == null && semester == null) {
      return null;
    }

    return Mahasiswa(
      uid: uid,
      nama: prefs.getString('mhs_${uid}_nama') ?? '-',
      nim: nim ?? '-',
      prodi: prodi ?? '-',
      semester: semester ?? '-',
      email: prefs.getString('mhs_${uid}_email') ?? '-',
    );
  }
}