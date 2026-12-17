# Aplikasi Flutter + REST API & FCM Notification (`latihan_mandiri_autentikasi_dan_notifikasi`)

Aplikasi mobile berbasis Flutter yang terintegrasi dengan **Firebase Authentication**, **Firebase Cloud Messaging (FCM)**, dan backend REST API **`notification_api`** (Python Flask + MySQL) melalui tunnel publik (**ngrok**).

> **Branch `main` (Materi 9 — Flutter + REST API):** Sinkronisasi user & device FCM otomatis ke backend, pengelolaan profil mahasiswa, Kotak Masuk notifikasi, serta penandaan status **sudah dibaca** otomatis saat notifikasi dibuka.

## Identitas Mahasiswa

- **Nama:** Muhamad Miftahul Ulum
- **NIM:** 1124160131
- **Program Studi:** Teknik Informatika
- **Perguruan Tinggi:** Global Institute

## Fitur Aplikasi

1. **Login & Logout (Firebase Auth):** Autentikasi Email & Password dengan pengiriman `Authorization: Bearer <Firebase ID Token>` ke backend serta penghapusan token device otomatis saat logout (`DELETE /api/me/devices/<token>`).
2. **Sinkronisasi User & FCM Device Otomatis:** Saat Dashboard dibuka, aplikasi otomatis memanggil `POST /api/me/login` dan `POST /api/me/devices` (serta listener `onTokenRefresh`) sehingga HP langsung terdaftar di Web Admin.
3. **Dashboard User & Edit Profil:** Menampilkan profil mahasiswa dari MySQL (Nama, NIM, Prodi, Angkatan, No. HP, Role), badge jumlah notifikasi belum dibaca, dan form edit profil (`GET/PUT /api/me`) dengan validasi per kolom.
4. **Kotak Masuk Notifikasi:** Daftar riwayat notifikasi (`GET /api/me/notifications`) dengan badge jumlah belum dibaca, filter **Belum dibaca saja**, pull-to-refresh, dan aksi **Tandai Semua Dibaca** (`PATCH /api/me/notifications/read-all`).
5. **Push Notification (FCM) & Detail Notifikasi:** Menerima notifikasi pada kondisi foreground, background, dan terminated (termasuk tampilan notifikasi lokal Android), lalu membuka **Detail Notifikasi** lengkap dengan data payload saat diklik.

## Teknologi

- Flutter & Dart (`http`, `firebase_auth`, `firebase_messaging`, `flutter_local_notifications`)
- Firebase Authentication & Firebase Cloud Messaging
- Backend REST API: Python Flask + MySQL (`notification_api`)
- Tunneling publik: `ngrok`

## Arsitektur Sistem

```mermaid
flowchart LR
    Admin["Web Admin (Browser)"]
    API["notification_api (Flask + MySQL)"]
    Ngrok["Tunnel ngrok (HTTPS)"]
    FCM["FCM Push Notification"]
    App["Aplikasi Flutter"]

    Admin -->|"X-API-Key (/api/...)"| API
    App -->|"Bearer Firebase ID Token (/api/me/...)"| Ngrok
    Ngrok --> API
    API -->|"Send Notification"| FCM
    FCM -->|"Push Notification (+ payload)"| App
    App -->|"GET / PUT / PATCH (/api/me/...)"| Ngrok
```

## Dokumentasi Pengujian (Materi 9)

### 1. Halaman Login, Dashboard & Popup Notifikasi

<table>
  <tr>
    <td align="center">
      <img src="screenshots/pertemuan11/login.jpeg" alt="Halaman Login Mahasiswa" width="240" /><br />
      <sub><b>1a. Halaman Login</b> (Email &amp; Password Firebase Auth)</sub>
    </td>
    <td align="center">
      <img src="screenshots/pertemuan11/dashboard.jpeg" alt="Dashboard User" width="240" /><br />
      <sub><b>1b. Dashboard User</b> (profil tersinkron &amp; badge notifikasi)</sub>
    </td>
    <td align="center">
      <img src="screenshots/pertemuan11/popup_notifikasi.jpeg" alt="Popup Notifikasi di Android" width="240" /><br />
      <sub><b>1c. Popup Notifikasi Android</b> (notifikasi masuk di perangkat)</sub>
    </td>
  </tr>
</table>

### 2. Web Admin — Device Terdaftar & Kirim Notifikasi

#### Daftar Device Terdaftar (`POST /api/me/devices`)
<img src="screenshots/pertemuan11/device.jpeg" alt="Daftar Device Terdaftar di Web Admin" width="680" />

#### Form Kirim Notifikasi (`POST /api/notifications`)
<img src="screenshots/pertemuan11/kirim_notif_api.jpeg" alt="Form Kirim Notifikasi di Web Admin" width="680" />

### 3. Kotak Masuk & Detail Notifikasi

<table>
  <tr>
    <td align="center">
      <img src="screenshots/pertemuan11/daftar_kontak_masuk.jpeg" alt="Kotak Masuk Notifikasi" width="260" /><br />
      <sub><b>3a. Kotak Masuk</b> (daftar pesan &amp; filter belum dibaca)</sub>
    </td>
    <td align="center">
      <img src="screenshots/pertemuan11/detai_notifikasi.jpeg" alt="Detail Notifikasi dan Data Payload" width="260" /><br />
      <sub><b>3b. Detail Notifikasi</b> &amp; <code>Data Payload</code></sub>
    </td>
  </tr>
</table>

### 4. Web Admin — Riwayat Pengiriman & Status Dibaca

<img src="screenshots/pertemuan11/halaman_riwayat_dari_api.jpeg" alt="Riwayat Notifikasi dan Status Dibaca di Web Admin" width="680" />

## Struktur Project

```text
latihan_mandiri_autentikasi_dan_notifikasi/
├── android/
├── ios/
├── lib/
│   ├── api/
│   │   ├── api_config.dart
│   │   └── api_service.dart
│   ├── models/
│   │   ├── app_notification.dart
│   │   ├── mahasiswa.dart
│   │   └── user_profile.dart
│   ├── pages/
│   │   ├── edit_profile_page.dart
│   │   ├── login_page.dart
│   │   ├── profile_page.dart
│   │   ├── register_page.dart
│   │   └── splash_page.dart
│   ├── screens/
│   │   ├── dashboard_screen.dart
│   │   ├── inbox_screen.dart
│   │   ├── notification_detail_screen.dart
│   │   └── profile_screen.dart
│   ├── services/
│   │   └── notification_service.dart
│   ├── widgets/
│   │   └── fcm_token_card.dart
│   ├── firebase_options.dart
│   └── main.dart
├── linux/
├── macos/
├── screenshots/
│   └── pertemuan11/
│       ├── daftar_kontak_masuk.jpeg
│       ├── dashboard.jpeg
│       ├── detai_notifikasi.jpeg
│       ├── device.jpeg
│       ├── halaman_riwayat_dari_api.jpeg
│       ├── kirim_notif_api.jpeg
│       ├── login.jpeg
│       └── popup_notifikasi.jpeg
├── test/
├── web/
│   ├── icons/
│   ├── favicon.png
│   ├── firebase-messaging-sw.js
│   ├── index.html
│   └── manifest.json
├── windows/
├── analysis_options.yaml
├── firebase.json
├── pubspec.lock
├── pubspec.yaml
└── README.md
```

## Cara Menjalankan Aplikasi

Pastikan **Flutter SDK** sudah terpasang dan backend **`notification_api`** (MySQL + Flask) sudah aktif.

### 1. Jalankan Backend & Tunnel `ngrok`

1. Aktifkan virtual environment lalu jalankan server Flask (`notification_api`):
   ```bash
   source venv/bin/activate
   python3 app.py
   ```
2. Jalankan `ngrok` di terminal terpisah untuk mendapatkan URL publik HTTPS:
   ```bash
   ngrok http 5000
   ```

### 2. Jalankan Aplikasi Flutter

1. Masuk ke folder project dan ambil dependencies:
   ```bash
   flutter pub get
   ```
2. Jalankan aplikasi (sesuaikan URL `ngrok` atau base URL API bila diperlukan):
   ```bash
   flutter run --dart-define=API_BASE_URL=[https://scorch-barrel-enquirer.ngrok-free.dev/api](https://scorch-barrel-enquirer.ngrok-free.dev/api)
   ```
3. Login menggunakan akun Firebase, lalu uji sinkronisasi profil, Kotak Masuk, dan penerimaan notifikasi.
