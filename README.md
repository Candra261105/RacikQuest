# RacikQuest

[![CI](https://github.com/Candra261105/RacikQuest/actions/workflows/ci.yml/badge.svg)](https://github.com/Candra261105/RacikQuest/actions/workflows/ci.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

Game edukasi farmasi dasar berbasis Flutter + REST API Laravel. Siswa mengerjakan misi bertimer tentang alat, bahan dummy, urutan peracikan, etiket, dan sikap aman; guru/admin mengelola level, misi, siswa, dan badge melalui API dan dashboard.

> **Peringatan materi:** seluruh bahan, misi, dan istilah adalah **data dummy edukasi**, bukan panduan medis, dosis, resep, atau instruksi meracik obat nyata. Materi wajib ditelaah guru farmasi/apoteker sebelum digunakan di kelas.

> Data pada screenshot adalah data demo dari seeder untuk dokumentasi.

## Tampilan aplikasi

| Halaman masuk (desktop) | Dashboard siswa (desktop) |
| --- | --- |
| <img src="docs/screenshots/login-desktop.png" alt="Halaman masuk RacikQuest dengan pilihan Siswa dan Guru/Admin serta foto laboratorium" width="420"> | <img src="docs/screenshots/dashboard-siswa-desktop.png" alt="Dashboard siswa RacikQuest dengan kartu skor, badge, level, dan progres belajar" width="420"> |

| Dashboard siswa (mobile) | Daftar level | Misi level 1 | Detail misi | Kuis bertimer |
| --- | --- | --- | --- | --- |
| <img src="docs/screenshots/dashboard-siswa-mobile.png" alt="Dashboard siswa RacikQuest pada layar ponsel" width="165"> | <img src="docs/screenshots/level-mobile.png" alt="Daftar level praktikum pada layar ponsel" width="165"> | <img src="docs/screenshots/misi-mobile.png" alt="Daftar misi level 1 pada layar ponsel" width="165"> | <img src="docs/screenshots/detail-misi-mobile.png" alt="Detail misi sebelum mulai mengerjakan" width="165"> | <img src="docs/screenshots/kuis-mobile.png" alt="Tampilan kuis pilihan ganda dengan timer dari server" width="165"> |

Screenshot diambil dari build web nyata yang terhubung ke API lokal dengan SQLite demo terpisah.

## Fitur

### Siswa

- Masuk memakai **NIPD + kata sandi** (NIPD saja bukan autentikasi), sesi dipulihkan selama aplikasi masih terbuka.
- Dashboard berisi total skor, badge aktif, level terakhir, dan progres belajar (jumlah misi dicoba dan akurasi).
- Empat level, 13 misi dummy, dan 5 badge dari seeder. Tipe misi: pilih semua jawaban benar dan susun urutan.
- Setiap misi dimulai lewat server (`POST /api/mission/{id}/start`), diberi timer, lalu dinilai di server. Setiap percobaan hanya bisa dinilai satu kali.
- Riwayat nilai, peringkat kelas, dan informasi badge.

### Admin/Guru

<img src="docs/screenshots/admin-desktop.png" alt="Dashboard admin/guru RacikQuest menampilkan ringkasan kelas dan daftar siswa" width="640">

- Masuk memakai email + kata sandi dengan peran `admin`.
- Dashboard ringkasan kelas: jumlah siswa, percobaan misi, level, badge, dan ringkasan siswa.
- Kelola level, misi (beserta opsi jawaban), siswa, dan badge melalui drawer aplikasi dan endpoint `/api/admin/*`.

### Keamanan yang sudah diterapkan

- Laravel Sanctum untuk siswa dan admin; middleware peran (`role:siswa`, `role:admin`).
- Kepemilikan data: siswa hanya dapat mengakses dashboard, progres, dan riwayat miliknya; percobaan mengakses data siswa lain menghasilkan 404.
- Kunci jawaban (`is_correct`, `urutan_benar`) disembunyikan dari respons misi siswa; jawaban juga divalidasi harus milik misi yang dikerjakan.
- Waktu dihitung dari jam server; attempt disimpan di tabel `mission_attempts` dan diklaim dalam transaksi agar tidak bisa dinilai dua kali.
- Rate limit login 10 permintaan/menit dan API 120 permintaan/menit, CORS whitelist via `CORS_ALLOWED_ORIGINS`, endpoint `seed-demo` HTTP dihapus, dan kata sandi tidak disimpan di perangkat.
- Token Sanctum di aplikasi Flutter disimpan di memori proses; pengguna perlu login ulang setelah aplikasi ditutup.

## Struktur repositori

```text
.
├── api_laravel/           # REST API Laravel 13 + Sanctum + tes PHPUnit
├── aplikasi_flutter/      # Aplikasi Flutter siswa dan admin/guru
├── docs/screenshots/      # Screenshot aplikasi nyata
├── .github/workflows/     # CI: tes API, Pint, analyze, tes Flutter, build web
├── SECURITY.md            # Kebijakan dan batasan keamanan
└── LICENSE                # MIT
```

## Menjalankan secara lokal

Prasyarat yang diuji: PHP 8.3 (ekstensi `mbstring`, `pdo_sqlite`/`pdo_mysql`, `xml`, `curl`, `zip`), Composer 2, dan Flutter stable (Dart 3.12+). Pengujian terakhir memakai PHP 8.3.6 dan Flutter 3.50.4/Dart 3.14.4.

### 1. API Laravel

Konfigurasi default `.env.example` memakai MySQL (`DB_CONNECTION=mysql`, database `racikquest`). Untuk pengembangan tanpa MySQL, SQLite juga didukung:

```bash
cd api_laravel
composer install
cp .env.example .env
php artisan key:generate

# Opsi A — SQLite lokal (tanpa MySQL):
touch database/database.sqlite
DB_CONNECTION=sqlite DB_DATABASE="$(pwd)/database/database.sqlite" php artisan migrate:fresh --seed
DB_CONNECTION=sqlite DB_DATABASE="$(pwd)/database/database.sqlite" php artisan serve --host=127.0.0.1 --port=8000

# Opsi B — MySQL: buat database `racikquest`, sesuaikan .env, lalu:
# php artisan migrate:fresh --seed
# php artisan serve --host=127.0.0.1 --port=8000
```

Untuk konfigurasi tetap, isi `DB_CONNECTION=sqlite` dan `DB_DATABASE=/path/absolut/database/database.sqlite` di `.env` agar tidak perlu menuliskan env di setiap perintah. Default CORS mengizinkan `http://localhost:8081` dan `http://127.0.0.1:8081`.

### Akun dummy hasil seeder

| Peran | Kredensial masuk | Password |
| --- | --- | --- |
| Siswa | NIPD `1234567890` (`siswa@racikquest.test`) | `password` |
| Siswa | NIPD `1234567891` (`siswa2@racikquest.test`) | `password` |
| Siswa | NIPD `1234567892` (`siswa3@racikquest.test`) | `password` |
| Admin/Guru | email `admin@racikquest.test` | `password` |

### 2. Aplikasi Flutter

```bash
cd aplikasi_flutter
flutter pub get
flutter run -d chrome --web-port=8081 --dart-define=ALAMAT_API=http://127.0.0.1:8000/api
```

- Android Emulator: `flutter run --dart-define=ALAMAT_API=http://10.0.2.2:8000/api`
- Build web: `flutter build web --release --dart-define=ALAMAT_API=http://127.0.0.1:8000/api`
- Default `ALAMAT_API` di kode adalah `http://127.0.0.1:8000/api`; gunakan `--dart-define` bila API berjalan di port/host lain.

## Aturan skor dan badge

- Misi dinilai **di server** berdasarkan `attempt_id` dan waktu server.
- Jawaban benar dalam batas waktu (`elapsed <= timer`): **100 poin** dan status `LULUS`.
- Bonus waktu **+50 poin** jika jawaban benar dan selesai **sebelum** timer habis (`elapsed < timer`).
- Jawaban salah atau melewati timer: **0 poin**; respons mencatat `penalti: 20` sebagai informasi, tanpa mengurangi skor misi lain.
- Total skor siswa adalah **jumlah skor terbaik per misi** (bukan akumulasi semua percobaan).
- Ambang badge dari seeder: Racik Pemula (0), Asisten Racik (300), Racik Terampil (700), Master Racik (1200), Legenda Laboratorium (1800).

## Pengujian

```bash
# api_laravel
php artisan test        # 14 tes, 75 assertion
./vendor/bin/pint --test

# aplikasi_flutter
flutter analyze --no-fatal-infos
flutter test            # 4 tes
```

Catatan: Flutter 3.50.4 menampilkan info `deprecated_member_use` untuk `package:flutter/material.dart`; belum dimigrasikan ke `package:material_ui/material_ui.dart`, sehingga CI memakai `--no-fatal-infos`. Tidak ada error/warning lain.

## Materi edukasi dan batasan konten

- Semua nama bahan/misi adalah **dummy** (misalnya "Bahan A", "Bahan B", "Zat tambahan simulasi") dan sengaja tidak memuat dosis, nama obat nyata, atau klaim menyembuhkan penyakit.
- Materi perlu ditelaah **guru farmasi/apoteker** sebelum dipakai di kelas, termasuk kesesuaian istilah alat (mortar, stamper, sudip, kertas puyer, timbangan) dan urutan kerja.
- Aplikasi ini tidak boleh dijadikan referensi praktik kefarmasian nyata.

## Batasan keamanan dan arsitektur

- Token Sanctum disimpan di memori proses Flutter; setelah aplikasi ditutup pengguna login ulang. Tidak ada refresh token atau penyimpanan token persisten.
- Belum ada verifikasi email, reset password mandiri, 2FA, atau audit log perubahan admin.
- Rate limit memakai cache database/bawaan Laravel; untuk produksi gunakan cache bersama (Redis) dan HTTPS.
- Lihat [SECURITY.md](SECURITY.md) untuk checklist sebelum deploy.

## Kontributor

- **Arnzl** (`arzatrpl@gmail.com`) — pengembang awal RacikQuest.
- **Candra261105** — maintainer repositori.

## Lisensi dan atribusi aset

Kode proyek ini dilisensikan di bawah [MIT License](LICENSE) © 2026 Arnzl dan Candra261105. Aset pihak ketiga memiliki lisensi/sumber terpisah:

| Aset | Sumber | Lisensi / catatan |
| --- | --- | --- |
| `aplikasi_flutter/assets/images/laboratorium.jpg` | [Chemicals in Beakers — Pexels photo 3735712](https://www.pexels.com/photo/chemicals-in-beakers-3735712/) oleh **Polina Tankilevitch** | [Pexels License](https://www.pexels.com/license/) — gratis dipakai dan dimodifikasi (di-crop/diberi overlay); atribusi tidak wajib tetapi dicantumkan. Tidak boleh dijual sebagai salinan stok mentah atau menyiratkan dukungan fotografer. |
| `aplikasi_flutter/assets/fonts/Jakarta.ttf` | **Plus Jakarta Sans** — The Plus Jakarta Sans Project Authors (Tokotype), https://github.com/tokotype/PlusJakartaSans | [SIL Open Font License 1.1](aplikasi_flutter/assets/fonts/OFL.txt) |
| Referensi arah visual | [ON Pharma — Equatorial](https://www.rusubortun.ro/project/equatorial-on-pharma/) | Inspirasi identitas visual hijau tua/oranye bata; tidak menyalin layout atau aset. |
| Referensi arah visual | [Atrium — Gamified Medical Learning Mobile App UI/UX](https://www.behance.net/gallery/254013967/Atrium-Gamified-Medical-Learning-Mobile-App-UIUX) | Inspirasi pola misi/progres/hadiah; tidak menyalin layout atau aset. |

Fotografer, desainer, dan pembuat font tidak memberikan dukungan atau afiliasi terhadap proyek ini.
