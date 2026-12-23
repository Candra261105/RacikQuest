<?php

namespace Database\Seeders;

use App\Models\Badge;
use App\Models\Misi;
use App\Models\OpsiMisi;
use App\Models\Tingkat;
use App\Models\User;
use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    use WithoutModelEvents;

    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        User::updateOrCreate(['email' => 'siswa@racikquest.test'], [
            'name' => 'Fateh Siswa',
            'nipd' => '1234567890',
            'nisn' => '0987654321',
            'password' => Hash::make('password'),
            'role' => 'siswa',
        ]);

        User::updateOrCreate(['email' => 'admin@racikquest.test'], [
            'name' => 'Bu Guru Rina',
            'nipd' => null,
            'password' => Hash::make('password'),
            'role' => 'admin',
        ]);

        User::updateOrCreate(['email' => 'siswa2@racikquest.test'], [
            'name' => 'Aulia Ramadhani',
            'nipd' => '1234567891',
            'nisn' => '0987654322',
            'password' => Hash::make('password'),
            'role' => 'siswa',
        ]);

        User::updateOrCreate(['email' => 'siswa3@racikquest.test'], [
            'name' => 'Bima Sakti',
            'nipd' => '1234567892',
            'nisn' => '0987654323',
            'password' => Hash::make('password'),
            'role' => 'siswa',
        ]);

        foreach ([
            ['Racik Pemula', 'Mulai mengenal alat dan bahan simulasi.', 0, 'pemula'],
            ['Asisten Racik', 'Mampu menyelesaikan beberapa misi dasar.', 300, 'asisten'],
            ['Racik Terampil', 'Teliti memilih alat, bahan, dan urutan kerja.', 700, 'terampil'],
            ['Master Racik', 'Menguasai seluruh misi pembelajaran RacikQuest.', 1200, 'master'],
            ['Legenda Laboratorium', 'Konsisten menyelesaikan banyak tantangan edukasi.', 1800, 'legenda'],
        ] as [$nama, $deskripsi, $minimum, $icon]) {
            Badge::updateOrCreate(['nama_badge' => $nama], [
                'nama_badge' => $nama,
                'deskripsi' => $deskripsi,
                'minimum_score' => $minimum,
                'icon' => $icon,
            ]);
        }

        $levelSatu = Tingkat::updateOrCreate(['nama_level' => 'Level 1 - Pengenalan Alat Racik'], [
            'nama_level' => 'Level 1 - Pengenalan Alat Racik',
            'deskripsi' => 'Siswa memilih alat racik yang tepat untuk simulasi pembuatan puyer.',
            'tingkat_kesulitan' => 'Mudah',
        ]);

        $this->buatMisi($levelSatu, 'Pilih Alat Untuk Membuat Puyer', 'Pilih semua alat yang dibutuhkan untuk simulasi racik puyer.', 'alat', 60, [
            ['Mortar', true], ['Stamper', true], ['Sudip', true], ['Kertas puyer', true], ['Timbangan', true], ['Gelas saji', false],
        ]);
        $this->buatMisi($levelSatu, 'Kenali Alat Penimbang', 'Pilih alat yang berhubungan dengan penimbangan bahan simulasi.', 'alat', 55, [
            ['Timbangan digital', true], ['Kertas timbang', true], ['Anak timbang simulasi', true], ['Spatula', true], ['Termometer ruangan', false], ['Gelas minum', false],
        ]);
        $this->buatMisi($levelSatu, 'Alat Kebersihan Area Racik', 'Pilih perlengkapan untuk menjaga meja simulasi tetap bersih.', 'alat', 50, [
            ['Lap bersih', true], ['Sarung tangan', true], ['Masker', true], ['Tempat sampah', true], ['Speaker musik', false], ['Buku cerita', false],
        ]);
        $this->buatMisi($levelSatu, 'Susun Alat Sebelum Praktik', 'Urutkan persiapan alat sebelum simulasi dimulai.', 'urutan', 80, [
            'Cuci tangan', 'Bersihkan meja', 'Siapkan mortar dan stamper', 'Siapkan kertas puyer', 'Periksa timbangan',
        ]);

        $levelDua = Tingkat::updateOrCreate(['nama_level' => 'Level 2 - Pemilihan Bahan Simulasi'], [
            'nama_level' => 'Level 2 - Pemilihan Bahan Simulasi',
            'deskripsi' => 'Siswa memilih bahan dummy edukasi tanpa dosis medis nyata.',
            'tingkat_kesulitan' => 'Sedang',
        ]);

        $this->buatMisi($levelDua, 'Pilih Bahan Dummy Edukasi', 'Pilih bahan simulasi yang sesuai dengan misi pembelajaran.', 'bahan', 75, [
            ['Bahan A', true], ['Bahan B', true], ['Pengisi', true], ['Zat tambahan simulasi', true], ['Bahan medis nyata', false],
        ]);
        $this->buatMisi($levelDua, 'Pisahkan Bahan Aman dan Tidak Aman', 'Pilih item yang aman digunakan sebagai contoh edukasi non-medis.', 'bahan', 70, [
            ['Serbuk tepung dummy', true], ['Label simulasi', true], ['Pewarna makanan simulasi', true], ['Kapsul kosong latihan', true], ['Obat resep pasien', false], ['Bahan tanpa label', false],
        ]);
        $this->buatMisi($levelDua, 'Cek Label Bahan', 'Pilih informasi yang harus dicek sebelum bahan simulasi dipakai.', 'bahan', 70, [
            ['Nama bahan', true], ['Tanggal kedaluwarsa simulasi', true], ['Kondisi wadah', true], ['Label edukasi', true], ['Warna favorit siswa', false], ['Harga toko', false],
        ]);
        $this->buatMisi($levelDua, 'Urutan Pemeriksaan Bahan', 'Susun urutan pemeriksaan bahan dummy sebelum diracik.', 'urutan', 90, [
            'Baca nama bahan', 'Periksa label edukasi', 'Periksa kondisi wadah', 'Pastikan takaran simulasi', 'Letakkan di area kerja',
        ]);

        $levelTiga = Tingkat::updateOrCreate(['nama_level' => 'Level 3 - Urutan Peracikan'], [
            'nama_level' => 'Level 3 - Urutan Peracikan',
            'deskripsi' => 'Siswa menyusun urutan kerja peracikan secara aman dan edukatif.',
            'tingkat_kesulitan' => 'Sulit',
        ]);

        $this->buatMisi($levelTiga, 'Susun Urutan Peracikan', 'Urutkan langkah simulasi peracikan dari awal sampai etiket simulasi.', 'urutan', 120, [
            'Siapkan alat', 'Siapkan bahan', 'Haluskan bahan', 'Campurkan bahan', 'Bagi ke kertas puyer', 'Beri etiket simulasi',
        ]);
        $this->buatMisi($levelTiga, 'Evaluasi Kesalahan Racik', 'Pilih tindakan yang tepat jika terjadi kesalahan dalam simulasi.', 'sikap', 85, [
            ['Hentikan proses', true], ['Catat kesalahan', true], ['Laporkan ke guru', true], ['Ulangi dari langkah aman', true], ['Sembunyikan kesalahan', false], ['Tetap lanjut tanpa cek', false],
        ]);
        $this->buatMisi($levelTiga, 'Etiket dan Edukasi Dummy', 'Pilih informasi yang tepat untuk etiket simulasi edukasi.', 'etiket', 80, [
            ['Nama misi', true], ['Tanggal simulasi', true], ['Label bukan obat nyata', true], ['Nama siswa', true], ['Dosis medis asli', false], ['Klaim menyembuhkan penyakit', false],
        ]);

        $levelEmpat = Tingkat::updateOrCreate(['nama_level' => 'Level 4 - Tantangan Cepat'], [
            'nama_level' => 'Level 4 - Tantangan Cepat',
            'deskripsi' => 'Misi ringkas untuk melatih ketelitian, kecepatan, dan keputusan aman.',
            'tingkat_kesulitan' => 'Tantangan',
        ]);

        $this->buatMisi($levelEmpat, 'Checklist Sebelum Submit', 'Pilih hal yang wajib dicek sebelum jawaban dikirim.', 'sikap', 45, [
            ['Semua alat dipilih sesuai misi', true], ['Bahan dummy sudah benar', true], ['Urutan kerja masuk akal', true], ['Tidak memakai data medis nyata', true], ['Asal klik agar cepat', false], ['Mengabaikan timer sepenuhnya', false],
        ]);
        $this->buatMisi($levelEmpat, 'Urutan Menutup Praktik', 'Susun langkah menutup sesi praktik edukasi.', 'urutan', 75, [
            'Kumpulkan sisa bahan dummy', 'Bersihkan alat', 'Rapikan meja', 'Catat hasil belajar', 'Logout dari aplikasi',
        ]);
    }

    private function buatMisi(Tingkat $level, string $namaMisi, string $deskripsi, string $tipe, int $timer, array $opsi): void
    {
        $misi = Misi::updateOrCreate(['nama_misi' => $namaMisi], [
            'level_id' => $level->id,
            'nama_misi' => $namaMisi,
            'deskripsi' => $deskripsi,
            'tipe_misi' => $tipe,
            'timer' => $timer,
        ]);

        OpsiMisi::where('mission_id', $misi->id)->delete();

        foreach ($opsi as $index => $item) {
            if ($tipe === 'urutan') {
                OpsiMisi::create([
                    'mission_id' => $misi->id,
                    'nama_opsi' => $item,
                    'tipe_opsi' => $tipe,
                    'is_correct' => true,
                    'urutan_benar' => $index + 1,
                ]);

                continue;
            }

            OpsiMisi::create([
                'mission_id' => $misi->id,
                'nama_opsi' => $item[0],
                'tipe_opsi' => $tipe,
                'is_correct' => $item[1],
            ]);
        }
    }
}
