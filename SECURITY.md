# Kebijakan Keamanan

## Versi yang didukung

Perbaikan keamanan diterima untuk branch `main` (versi 1.0.x).

## Melaporkan kerentanan

Jangan membuka issue publik yang memuat detail eksploitasi, token, atau kredensial.
Gunakan fitur **Security → Report a vulnerability** (GitHub Security Advisories) pada repositori ini, atau hubungi maintainer melalui GitHub. Sertakan versi, langkah reproduksi, dan dampak yang terlihat. Laporan akan ditinjau sebelum perbaikan dirilis.

## Cakupan keamanan

Yang sudah diterapkan dan diuji pada API Laravel:

- Autentikasi Laravel Sanctum untuk siswa dan admin/guru. NIPD saja bukan autentikasi; siswa tetap memerlukan kata sandi.
- Otorisasi berbasis peran (`role:siswa`, `role:admin`) dan kepemilikan data (siswa hanya melihat data/riwayat miliknya; akses ke data siswa lain menghasilkan 404 agar keberadaan data tidak terbocor).
- Penilaian misi di server: jawaban benar/salah, timer, dan bonus waktu dihitung server. Setiap percobaan harus dimulai lewat `POST /api/mission/{id}/start` dan hanya dapat dinilai satu kali (single-use attempt).
- Kunci jawaban (`is_correct`, `urutan_benar`) disembunyikan dari respons misi untuk siswa.
- Rate limit login 10 permintaan/menit per IP dan API 120 permintaan/menit; percobaan `seed-demo` lewat HTTP sudah dihapus.
- CORS memakai daftar origin lewat `CORS_ALLOWED_ORIGINS`.
- Token di aplikasi Flutter disimpan di memori proses (perlu login ulang setelah aplikasi ditutup); kata sandi tidak disimpan di perangkat.

## Batasan yang perlu diketahui

- Seluruh materi, bahan, dan misi adalah **data dummy edukasi**, bukan panduan medis, dosis, atau resep. Materi perlu ditelaah guru farmasi sebelum digunakan di kelas.
- Belum ada verifikasi email, reset password mandiri, 2FA, atau audit log perubahan admin.
- Akun demo pada seeder memakai password `password` dan hanya untuk pengembangan lokal.
- Skor dan percobaan disimpan di database aplikasi; jika database publik direset, riwayat dapat hilang.
- Aplikasi web Flutter memerlukan HTTPS dan origin CORS yang tepat saat produksi.

## Sebelum deploy produksi

1. Salin `.env.example` ke `.env`, atur `APP_ENV=production`, `APP_DEBUG=false`, dan `APP_KEY` acak.
2. Ganti seluruh akun demo dan password default; gunakan password kuat.
3. Aktifkan HTTPS di belakang reverse proxy dan batasi `CORS_ALLOWED_ORIGINS`.
4. Gunakan database MySQL terkelola dengan backup; jangan memakai SQLite demo di publik.
5. Jangan pernah meng-commit `.env`, `auth.json`, atau dump database.
