# RacikQuest (Flutter)

Aplikasi klien RacikQuest untuk siswa dan admin/guru. Lihat [README utama](../README.md) untuk fitur, screenshot, aturan skor, dan batasan materi.

## Menjalankan

```bash
flutter pub get
flutter run -d chrome --web-port=8081 --dart-define=ALAMAT_API=http://127.0.0.1:8000/api
```

Untuk Android Emulator:

```bash
flutter run --dart-define=ALAMAT_API=http://10.0.2.2:8000/api
```

Alamat API diatur lewat `--dart-define=ALAMAT_API=...` (default `http://127.0.0.1:8000/api`).

## Pengujian

```bash
flutter analyze --no-fatal-infos
flutter test
```

Token Sanctum disimpan di memori proses, sehingga pengguna perlu login ulang setelah aplikasi ditutup.
