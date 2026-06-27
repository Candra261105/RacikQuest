# RacikQuest

RacikQuest adalah game edukasi misi peracikan obat untuk pembelajaran farmasi dasar. Data bahan dan misi bersifat dummy edukasi, bukan untuk dosis atau resep medis nyata.

## Struktur Proyek

- `api_laravel`: REST API Laravel dan database MySQL.
- `aplikasi_flutter`: aplikasi Flutter untuk siswa dan admin/guru.

## Akun Dummy

- Siswa: `siswa@racikquest.test` / `password`
- Admin/Guru: `admin@racikquest.test` / `password`

## Menjalankan API Laravel

1. Buka Laragon dan nyalakan MySQL.
2. Buat database MySQL bernama `racikquest`.
3. Masuk ke folder `api_laravel`.
4. Jalankan `composer install` jika folder `vendor` belum ada.
5. Jalankan `php artisan migrate:fresh --seed`.
6. Jalankan `php artisan serve`.

API berjalan di `http://127.0.0.1:8000/api`.

## Menjalankan Flutter

1. Masuk ke folder `aplikasi_flutter`.
2. Jalankan `flutter pub get`.
3. Jalankan `flutter run`.

Jika memakai Android Emulator, gunakan alamat API emulator:

```bash
flutter run --dart-define=ALAMAT_API=http://10.0.2.2:8000/api
```

Jika memakai Windows atau Chrome, default `http://127.0.0.1:8000/api` sudah cukup.

## Endpoint Utama

- `POST /api/login`
- `GET /api/levels`
- `GET /api/missions/{level_id}`
- `GET /api/mission/{id}`
- `POST /api/submit-answer`
- `GET /api/history/{user_id}`
- `GET /api/leaderboard`
- `GET /api/badges`
- `GET /api/admin/dashboard`

## Aturan Skor

- Jawaban benar: 100 poin.
- Jawaban salah: penalti 20 poin.
- Bonus waktu: 50 poin jika jawaban benar dan selesai sebelum timer habis.
- `LULUS` jika skor misi minimal 70.
