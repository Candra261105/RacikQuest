<?php

namespace App\Http\Controllers;

use App\Models\Badge;
use App\Models\BadgeSiswa;
use App\Models\Jawaban;
use App\Models\Misi;
use App\Models\Nilai;
use App\Models\Tingkat;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Database\Seeders\DatabaseSeeder;

class PengendaliRacikQuest extends Controller
{
    public function login(Request $request): JsonResponse
    {
        $data = $request->validate([
            'email' => ['required', 'email'],
            'password' => ['required', 'string'],
        ]);

        $pengguna = User::where('email', $data['email'])->first();

        if (! $pengguna || ! Hash::check($data['password'], $pengguna->password)) {
            return response()->json(['pesan' => 'Email atau kata sandi salah.'], 401);
        }

        return response()->json([
            'pesan' => 'Login berhasil.',
            'pengguna' => $this->ringkasanPengguna($pengguna),
        ]);
    }

    public function dashboardSiswa(int $userId): JsonResponse
    {
        $pengguna = User::findOrFail($userId);
        return response()->json($this->ringkasanPengguna($pengguna));
    }

    public function progressSiswa(int $userId): JsonResponse
    {
        $totalMisi = Misi::count();
        $misiSelesai = Nilai::where('user_id', $userId)->distinct('mission_id')->count('mission_id');
        $jawabanBenar = Jawaban::where('user_id', $userId)->where('is_correct', true)->count();
        $totalJawaban = Jawaban::where('user_id', $userId)->count();

        return response()->json([
            'total_misi' => $totalMisi,
            'misi_selesai' => $misiSelesai,
            'persentase' => $totalMisi > 0 ? round(($misiSelesai / $totalMisi) * 100) : 0,
            'jawaban_benar' => $jawabanBenar,
            'total_jawaban' => $totalJawaban,
            'akurasi' => $totalJawaban > 0 ? round(($jawabanBenar / $totalJawaban) * 100) : 0,
        ]);
    }

    public function levels(): JsonResponse
    {
        return response()->json(Tingkat::withCount('misi')->get());
    }

    public function missions(int $levelId): JsonResponse
    {
        return response()->json(Misi::where('level_id', $levelId)->with('tingkat')->get());
    }

    public function mission(int $id): JsonResponse
    {
        return response()->json(Misi::with(['tingkat', 'opsi'])->findOrFail($id));
    }

    public function submitAnswer(Request $request): JsonResponse
    {
        $data = $request->validate([
            'user_id' => ['required', 'exists:users,id'],
            'mission_id' => ['required', 'exists:missions,id'],
            'jawaban' => ['required', 'array'],
            'waktu_pengerjaan' => ['required', 'integer', 'min:0'],
        ]);

        $misi = Misi::with('opsi')->findOrFail($data['mission_id']);
        $jawabanDipilih = array_map('intval', $data['jawaban']);
        $benar = $this->cekJawaban($misi, $jawabanDipilih);
        $score = $benar ? 100 : 0;
        $penalti = $benar ? 0 : 20;
        $bonusWaktu = $benar && $data['waktu_pengerjaan'] < $misi->timer ? 50 : 0;
        $totalScore = max(0, $score + $bonusWaktu - $penalti);
        $status = $totalScore >= 70 ? 'LULUS' : 'BELUM LULUS';

        Jawaban::create([
            'user_id' => $data['user_id'],
            'mission_id' => $misi->id,
            'jawaban' => $jawabanDipilih,
            'is_correct' => $benar,
            'waktu_pengerjaan' => $data['waktu_pengerjaan'],
        ]);

        $nilai = Nilai::create([
            'user_id' => $data['user_id'],
            'mission_id' => $misi->id,
            'score' => $score,
            'bonus_waktu' => $bonusWaktu,
            'penalti' => $penalti,
            'total_score' => $totalScore,
            'status' => $status,
        ]);

        $badge = $this->sinkronkanBadge($data['user_id']);

        return response()->json([
            'pesan' => 'Jawaban berhasil dinilai.',
            'is_correct' => $benar,
            'nilai' => $nilai,
            'badge_aktif' => $badge,
            'total_skor_siswa' => $this->totalSkor($data['user_id']),
        ]);
    }

    public function history(int $userId): JsonResponse
    {
        $riwayat = Nilai::with(['misi.tingkat'])
            ->where('user_id', $userId)
            ->latest()
            ->get()
            ->map(fn (Nilai $nilai) => [
                'id' => $nilai->id,
                'nama_misi' => $nilai->misi->nama_misi,
                'nama_level' => $nilai->misi->tingkat->nama_level,
                'skor' => $nilai->total_score,
                'bonus_waktu' => $nilai->bonus_waktu,
                'penalti' => $nilai->penalti,
                'status' => $nilai->status,
                'tanggal' => $nilai->created_at->format('Y-m-d H:i'),
            ]);

        return response()->json($riwayat);
    }

    public function leaderboard(): JsonResponse
    {
        $peringkat = User::where('role', 'siswa')
            ->withSum('nilai as total_skor', 'total_score')
            ->get()
            ->sortByDesc('total_skor')
            ->values()
            ->map(fn (User $siswa, int $index) => [
                'peringkat' => $index + 1,
                'id' => $siswa->id,
                'nama' => $siswa->name,
                'total_skor' => (int) ($siswa->total_skor ?? 0),
                'badge' => $this->namaBadgeDariSkor((int) ($siswa->total_skor ?? 0)),
            ]);

        return response()->json($peringkat);
    }

    public function badges(): JsonResponse
    {
        return response()->json(Badge::orderBy('minimum_score')->get());
    }

    public function adminDashboard(): JsonResponse
    {
        $siswa = User::where('role', 'siswa')
            ->withSum('nilai as total_skor', 'total_score')
            ->get()
            ->map(fn (User $pengguna) => [
                'id' => $pengguna->id,
                'nama_siswa' => $pengguna->name,
                'email' => $pengguna->email,
                'total_skor' => (int) ($pengguna->total_skor ?? 0),
                'badge' => $this->namaBadgeDariSkor((int) ($pengguna->total_skor ?? 0)),
                'misi_selesai' => Nilai::where('user_id', $pengguna->id)->count(),
                'level_terakhir' => $this->levelTerakhir($pengguna->id),
            ]);

        return response()->json([
            'jumlah_siswa' => $siswa->count(),
            'jumlah_misi_dikerjakan' => Nilai::count(),
            'jumlah_level' => Tingkat::count(),
            'jumlah_badge' => Badge::count(),
            'siswa' => $siswa,
        ]);
    }

    public function seedDemo(DatabaseSeeder $seeder): JsonResponse
    {
        $seeder->run();

        return response()->json([
            'pesan' => 'Data demo RacikQuest berhasil disinkronkan.',
            'jumlah_level' => Tingkat::count(),
            'jumlah_misi' => Misi::count(),
        ]);
    }

    private function cekJawaban(Misi $misi, array $jawabanDipilih): bool
    {
        if ($misi->tipe_misi === 'urutan') {
            $urutanBenar = $misi->opsi
                ->sortBy('urutan_benar')
                ->pluck('id')
                ->map(fn ($id) => (int) $id)
                ->values()
                ->all();

            return $jawabanDipilih === $urutanBenar;
        }

        $opsiBenar = $misi->opsi
            ->where('is_correct', true)
            ->pluck('id')
            ->map(fn ($id) => (int) $id)
            ->sort()
            ->values()
            ->all();

        sort($jawabanDipilih);

        return $jawabanDipilih === $opsiBenar;
    }

    private function ringkasanPengguna(User $pengguna): array
    {
        $totalSkor = $this->totalSkor($pengguna->id);

        return [
            'id' => $pengguna->id,
            'nama' => $pengguna->name,
            'email' => $pengguna->email,
            'role' => $pengguna->role,
            'total_skor' => $totalSkor,
            'badge' => $this->namaBadgeDariSkor($totalSkor),
            'level_terakhir' => $this->levelTerakhir($pengguna->id),
        ];
    }

    private function totalSkor(int $userId): int
    {
        return (int) Nilai::where('user_id', $userId)->sum('total_score');
    }

    private function namaBadgeDariSkor(int $totalSkor): string
    {
        return Badge::where('minimum_score', '<=', $totalSkor)
            ->orderByDesc('minimum_score')
            ->value('nama_badge') ?? 'Racik Pemula';
    }

    private function sinkronkanBadge(int $userId): ?Badge
    {
        $totalSkor = $this->totalSkor($userId);
        $badge = Badge::where('minimum_score', '<=', $totalSkor)->orderByDesc('minimum_score')->first();

        if ($badge) {
            BadgeSiswa::firstOrCreate(['user_id' => $userId, 'badge_id' => $badge->id]);
        }

        return $badge;
    }

    private function levelTerakhir(int $userId): string
    {
        $nilai = Nilai::with('misi.tingkat')->where('user_id', $userId)->latest()->first();

        return $nilai?->misi?->tingkat?->nama_level ?? 'Belum mulai';
    }
}
