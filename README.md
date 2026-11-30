# Aplikasi Profil Mahasiswa — Autentikasi & Push Notification (FCM)

Aplikasi mobile berbasis **Flutter** dan **Firebase** untuk autentikasi mahasiswa, pengelolaan data profil lokal/cloud, sinkronisasi FCM Token secara reaktif, serta penanganan notifikasi (*foreground*, *background*, dan *terminated*) menuju halaman detail notifikasi.

---

## Fitur Utama

1. **Autentikasi & Manajemen Sesi (`SplashPage`, `LoginPage`, `RegisterPage`)**
   - Registrasi akun baru (`RegisterPage`) dan login pengguna (`LoginPage`) menggunakan **Firebase Authentication**.
   - Pengecekan sesi otomatis saat aplikasi dibuka (`SplashPage`) untuk mengarahkan pengguna ke halaman `ProfilePage` (jika sudah login) atau `LoginPage` (jika belum login).

2. **Profil Mahasiswa & Validasi Form (`ProfilePage`, `EditProfilePage`)**
   - Menampilkan informasi mahasiswa (`Nama`, `NIM`, `Program Studi`, `Semester`, `Email`, `UID`, dan `FCM Token`).
   - Penyimpanan data profil lokal menggunakan `SharedPreferences` (`Mahasiswa.loadFromLocal` / `saveToLocal`).
   - Validasi input ketat pada `EditProfilePage`:
     - **Nama Lengkap:** Wajib diisi, minimal 3 karakter.
     - **NIM:** Wajib diisi, hanya angka sepanjang 6–15 digit.
     - **Program Studi:** Wajib diisi, minimal 2 karakter.
     - **Semester:** Wajib diisi, angka bulat antara `1` hingga `14`.

3. **Sinkronisasi FCM Token Reaktif (`FcmTokenCard`, `NotificationService`)**
   - Mengambil dan memantau pembaruan FCM Token secara otomatis melalui `StreamController` (`tokenStream`) dan pemantauan perubahan token.
   - Mendukung fitur salin (*copy*) token ke clipboard untuk keperluan pengujian pengiriman notifikasi.

4. **Penanganan Push Notification Lengkap (`NotificationService`, `NotificationDetailScreen`)**
   - **Foreground:** Menampilkan notifikasi lokal melalui `flutter_local_notifications` dengan channel `high_importance_channel`, dan membuka `NotificationDetailScreen` saat notifikasi diklik.
   - **Background:** Menangani klik notifikasi sistem melalui `FirebaseMessaging.onMessageOpenedApp` langsung menuju `NotificationDetailScreen`.
   - **Terminated (Cold Start):** Mengonsumsi initial message pada `SplashPage` agar langsung membuka `NotificationDetailScreen` dengan tumpukan navigasi (`stack`) yang tepat—sehingga ketika tombol **Back** ditekan, pengguna diarahkan kembali ke `ProfilePage` (jika sudah login) atau `LoginPage` (jika belum login).

---

## Struktur Proyek

```text
lib/
├── models/
│   └── mahasiswa.dart                     # Model data mahasiswa & persistensi lokal
├── pages/
│   ├── edit_profile_page.dart             # Form ubah profil dengan validasi input
│   ├── login_page.dart                    # Halaman masuk akun
│   ├── profile_page.dart                  # Halaman profil utama & pemantauan tokenStream
│   ├── register_page.dart                 # Halaman pendaftaran akun mahasiswa baru
│   └── splash_page.dart                   # Cek sesi auth & resolusi initialMessage (terminated)
├── screens/
│   └── notification_detail_screen.dart    # Halaman detail judul, isi, dan payload data notifikasi
├── services/
│   └── notification_service.dart          # Konfigurasi FCM, local notifications, & routing notifikasi
├── widgets/
│   └── fcm_token_card.dart                # Kartu tampilan & salin FCM token
├── firebase_options.dart                  # Konfigurasi koneksi proyek Firebase
└── main.dart                              # Inisialisasi Firebase, NotificationService, & navigatorKey
