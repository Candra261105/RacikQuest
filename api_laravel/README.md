# RacikQuest API

REST API Laravel untuk RacikQuest: autentikasi siswa/admin dengan Sanctum, misi edukasi bertimer, penilaian di server, riwayat, leaderboard, badge, dan CRUD admin. Dokumentasi lengkap dan screenshot ada di [README utama](../README.md).

## Kebutuhan

- PHP 8.3+ dengan ekstensi `mbstring`, `pdo_sqlite`/`pdo_mysql`, `xml`, `curl`, `zip`
- Composer 2
- MySQL (default) atau SQLite untuk pengembangan

## Menjalankan

```bash
composer install
cp .env.example .env
php artisan key:generate
# Untuk MySQL: buat database `racikquest`, sesuaikan .env lalu:
php artisan migrate --seed
# Alternatif SQLite lokal:
# touch database/database.sqlite
# DB_CONNECTION=sqlite DB_DATABASE=$(pwd)/database/database.sqlite php artisan migrate --seed
php artisan serve --host=127.0.0.1 --port=8000
```

Atur `CORS_ALLOWED_ORIGINS` sesuai origin web (default `http://localhost:8081,http://127.0.0.1:8081`).

## Akun dummy (hasil seeder)

| Peran | Email / NIPD | Password |
| --- | --- | --- |
| Siswa | NIPD `1234567890` (`siswa@racikquest.test`) | `password` |
| Siswa | NIPD `1234567891` (`siswa2@racikquest.test`) | `password` |
| Siswa | NIPD `1234567892` (`siswa3@racikquest.test`) | `password` |
| Admin/Guru | `admin@racikquest.test` | `password` |

Seeder juga membuat 4 level, 13 misi dummy, dan 5 badge.

## Endpoint utama

- `POST /api/login` (admin/guru), `POST /api/login-siswa` (NIPD + password), `POST /api/logout`
- `GET /api/student/dashboard/{user_id}`, `GET /api/student/progress/{user_id}`
- `GET /api/levels`, `GET /api/missions/{level_id}`, `GET /api/mission/{id}`
- `POST /api/mission/{id}/start` (membuat attempt single-use, khusus siswa)
- `POST /api/submit-answer` (dinilai server, khusus siswa)
- `GET /api/history/{user_id}`, `GET /api/leaderboard`, `GET /api/badges`
- `GET /api/admin/dashboard` dan CRUD `/api/admin/*` (khusus admin)

## Pengujian

```bash
php artisan test
./vendor/bin/pint --test
```
