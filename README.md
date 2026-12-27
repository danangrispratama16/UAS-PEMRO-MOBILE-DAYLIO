# Daylio — Aplikasi Manajemen Tugas & Aktivitas Harian

**Daylio** adalah aplikasi mobile berbasis Flutter yang membantu mahasiswa mencatat, mengatur, dan memantau tugas kuliah serta kegiatan harian dalam satu tempat. Aplikasi ini menyelesaikan masalah tenggat tugas yang sering terlewat dan catatan aktivitas yang tercecer, dengan fitur tambah/ubah/hapus tugas, prioritas, tenggat waktu, tampilan kalender, statistik ringkasan, serta sinkronisasi data ke Firebase sehingga data tetap tersimpan dan dapat diakses kembali setelah login.

## Identitas

| | |
|---|---|
| **Nama** | Danang Rispa Pratama |
| **NIM** | 701240118 |
| **Kelas** | 5D Sistem Informasi |
| **Mata Kuliah** | Pemrograman Mobile (SIF65005) |
| **Dosen** | Ahmad Nasukha, S.Hum., M.S.I |

## Fitur

- **Autentikasi** — registrasi, login, dan logout akun menggunakan Firebase Authentication.
- **CRUD Tugas** — tambah, lihat, ubah, dan hapus tugas dengan dialog konfirmasi sebelum menghapus.
- **Prioritas & Tenggat** — pengaturan prioritas dan tanggal tenggat setiap tugas.
- **Kalender** — tampilan kalender untuk melihat jadwal tugas per tanggal.
- **Statistik** — ringkasan jumlah tugas dan progres penyelesaian.
- **Profil** — halaman profil pengguna dan pengaturan akun.
- **State Management** — pengelolaan state dengan Provider untuk data yang dipakai lintas halaman.
- **Penanganan Keadaan** — loading, empty state, dan error state ditangani di setiap layar data.
- **Tema & Ikon Custom** — nama aplikasi dan ikon sudah diganti (bukan bawaan Flutter).

## Screenshot

| Login | Beranda | Tugas |
|---|---|---|
| ![Login](screenshots/login.jpeg) | ![Beranda](screenshots/beranda.jpeg) | ![Tugas](screenshots/tugas.jpeg) |

| Kalender | Statistik | Profil |
|---|---|---|
| ![Kalender](screenshots/kalender.jpeg) | ![Statistik](screenshots/statistik.jpeg) | ![Profil](screenshots/profil.jpeg) |

## Teknologi & Paket

- **Flutter** 3.50.2 · **Dart** ^3.14.2 (null safety, Material 3)
- **Backend:** Firebase (Cloud Firestore + Firebase Authentication)
- **Paket pub.dev:**
  - `firebase_core` ^5.3.0
  - `cloud_firestore` ^7.3.0
  - `firebase_auth` ^7.2.0
  - `table_calendar` ^3.3.0
  - `google_fonts` 9.0.0
  - `intl` ^0.20.3
  - `flutter_svg` ^2.6.0
  - `material_ui` ^1.1.0
  - `cupertino_icons` ^1.0.8
- **Ikon aplikasi:** `flutter_launcher_icons` (`assets/icon/daylio-icon.png`)

## Struktur Project
lib/
├── main.dart
├── firebase_options.dart
├── config/
│ └── app_info.dart
├── data/
│ ├── auth_service.dart
│ └── task_repository.dart
├── models/
│ └── task.dart
├── screens/
│ ├── splash_screen.dart
│ ├── auth_gate.dart
│ ├── login_screen.dart
│ ├── register_screen.dart
│ ├── main_shell.dart
│ ├── home_screen.dart
│ ├── task_form_screen.dart
│ ├── calendar_screen.dart
│ ├── stats_screen.dart
│ ├── profile_screen.dart
│ └── placeholder_screen.dart
├── theme/
│ ├── app_colors.dart
│ └── app_theme.dart
└── widgets/
├── app_dialogs.dart
├── app_logo.dart
├── app_snackbar.dart
├── drop_in.dart
├── entrance.dart
├── fun_dialog.dart
├── gradient_background.dart
├── skeleton.dart
├── task_card.dart
└── wheel_nav.dart

text

## Cara Menjalankan

```bash
# 1. Clone repositori
git clone https://github.com/danangrispratama16/UAS-PEMRO-MOBILE-DAYLIO.git
cd UAS-PEMRO-MOBILE-DAYLIO

# 2. Ambil dependencies
flutter pub get

# 3. Jalankan aplikasi (pastikan device/emulator terhubung)
flutter run
Catatan Firebase: aplikasi membutuhkan konfigurasi Firebase (google-services.json di android/app/ dan firebase_options.dart). File konfigurasi sudah tersedia di repositori. Jika menjalankan di environment baru, pastikan project Firebase sudah terhubung atau jalankan flutterfire configure.

Unduh APK
APK release dapat diunduh di GitHub Releases:

🔗 Daylio.apk — v1.0.0

Video Penjelasan
🔗 Video Demo Daylio (https://drive.google.com/file/d/13GYwZ0jeSC6D5RlJPmTlWSTVPriWw4V3/view?usp=drivesdk)

Lisensi
Proyek ini dibuat untuk memenuhi UAS mata kuliah Pemrograman Mobile, Program Studi Sistem Informasi, UIN Sulthan Thaha Saifuddin Jambi.


