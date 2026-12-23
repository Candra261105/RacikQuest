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
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;

class PengendaliRacikQuest extends Controller
{
    public function login(Request $request): JsonResponse
    {
        return $this->authenticate($request, 'email');
    }

    public function loginSiswa(Request $request): JsonResponse
    {
        return $this->authenticate($request, 'nipd');
    }

    private function authenticate(Request $request, string $field): JsonResponse
    {
        $data = $request->validate([
            $field => ['required', 'string', 'max:255'],
            'password' => ['required', 'string', 'max:72'],
        ]);

        $pengguna = User::where($field, $data[$field])->first();

        if (! $pengguna || ($field === 'nipd' && $pengguna->role !== 'siswa')
            || ! Hash::check($data['password'], $pengguna->password)) {
            return response()->json(['pesan' => 'Identitas atau kata sandi salah.'], 401);
        }

        return response()->json([
            'pesan' => 'Login berhasil.',
            'token' => $pengguna->createToken('racikquest', ['*'], now()->addDays(7))->plainTextToken,
            'pengguna' => $this->ringkasanPengguna($pengguna),
        ]);
    }

    public function logout(Request $request): JsonResponse
    {
        $request->user()->currentAccessToken()?->delete();

        return response()->json(['pesan' => 'Sesi telah diakhiri.']);
    }

    public function dashboardSiswa(int $userId): JsonResponse
    {
        abort_unless($userId === auth()->id(), 404);
        $pengguna = User::findOrFail($userId);

        return response()->json($this->ringkasanPengguna($pengguna));
    }

    public function progressSiswa(int $userId): JsonResponse
    {
        abort_unless($userId === auth()->id(), 404);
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
        $misi = Misi::with(['tingkat', 'opsi'])->findOrFail($id);
        $misi->opsi->each->makeHidden(['is_correct', 'urutan_benar']);
        $misi->setRelation('opsi', $misi->opsi->shuffle());

        return response()->json($misi);
    }

    public function startMission(Request $request, int $id): JsonResponse
    {
        Misi::findOrFail($id);
        $attempt = DB::table('mission_attempts')->insertGetId([
            'user_id' => $request->user()->id, 'mission_id' => $id, 'started_at' => now(),
        ]);

        return response()->json(['attempt_id' => $attempt], 201);
    }

    public function submitAnswer(Request $request): JsonResponse
    {
        abort_if($request->has('user_id') && $request->input('user_id') != $request->user()->id, 403);
        $data = $request->validate([
            'user_id' => ['sometimes', 'integer'],
            'mission_id' => ['required', 'exists:missions,id'],
            'attempt_id' => ['required', 'integer'],
            'jawaban' => ['present', 'array', 'max:100'],
            'jawaban.*' => ['required', 'integer', 'distinct'],
        ]);

        $data['user_id'] = auth()->id();

        $misi = Misi::with('opsi')->findOrFail($data['mission_id']);
        $jawabanDipilih = array_map('intval', $data['jawaban']);
        abort_if(array_diff($jawabanDipilih, $misi->opsi->pluck('id')->all()) !== [], 422, 'Pilihan bukan milik misi ini.');

        return DB::transaction(function () use ($data, $misi, $jawabanDipilih) {
            $attempt = DB::table('mission_attempts')
                ->where('id', $data['attempt_id'])->where('user_id', $data['user_id'])
                ->where('mission_id', $misi->id)->first();
            abort_unless($attempt, 404);
            $claimed = DB::table('mission_attempts')->where('id', $attempt->id)
                ->whereNull('completed_at')->update(['completed_at' => now()]);
            abort_unless($claimed === 1, 409, 'Percobaan sudah dinilai. Mulai ulang misi.');
            $elapsed = max(0, (int) Carbon::parse($attempt->started_at)->diffInSeconds(now()));
            $benar = $elapsed <= $misi->timer && $misi->opsi->isNotEmpty()
                && $this->cekJawaban($misi, $jawabanDipilih);
            $score = $benar ? 100 : 0;
            $bonus = $benar && $elapsed < $misi->timer ? 50 : 0;
            Jawaban::create([
                'user_id' => $data['user_id'], 'mission_id' => $misi->id,
                'jawaban' => $jawabanDipilih, 'is_correct' => $benar,
                'waktu_pengerjaan' => $elapsed,
            ]);
            $nilai = Nilai::create([
                'user_id' => $data['user_id'], 'mission_id' => $misi->id,
                'score' => $score, 'bonus_waktu' => $bonus, 'penalti' => $benar ? 0 : 20,
                'total_score' => $score + $bonus, 'status' => $benar ? 'LULUS' : 'BELUM LULUS',
            ]);

            return response()->json([
                'pesan' => 'Jawaban berhasil dinilai.', 'is_correct' => $benar, 'nilai' => $nilai,
                'badge_aktif' => $this->sinkronkanBadge($data['user_id']),
                'total_skor_siswa' => $this->totalSkor($data['user_id']),
            ]);
        });
    }

    public function history(int $userId): JsonResponse
    {
        abort_unless($userId === auth()->id(), 404);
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
            ->get()
            ->each(function (User $siswa) {
                $siswa->total_skor = $siswa->totalSkor();
            })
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
            ->get()
            ->map(fn (User $pengguna) => [
                'id' => $pengguna->id,
                'nama_siswa' => $pengguna->name,
                'email' => $pengguna->email,
                'total_skor' => $pengguna->totalSkor(),
                'badge' => $this->namaBadgeDariSkor($pengguna->totalSkor()),
                'misi_selesai' => Nilai::where('user_id', $pengguna->id)->distinct('mission_id')->count('mission_id'),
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
        return User::findOrFail($userId)->totalSkor();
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
