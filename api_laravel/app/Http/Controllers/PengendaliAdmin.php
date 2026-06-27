<?php

namespace App\Http\Controllers;

use App\Models\Badge;
use App\Models\BadgeSiswa;
use App\Models\Misi;
use App\Models\Nilai;
use App\Models\OpsiMisi;
use App\Models\Tingkat;
use App\Models\User;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class PengendaliAdmin extends Controller
{
    public function loginSiswa(Request $request): JsonResponse
    {
        $data = $request->validate([
            'nipd' => ['required', 'string'],
        ]);

        $pengguna = User::where('nipd', $data['nipd'])->where('role', 'siswa')->first();

        if (!$pengguna) {
            return response()->json(['pesan' => 'NIPD tidak ditemukan.'], 404);
        }

        return response()->json([
            'pesan' => 'Login berhasil.',
            'pengguna' => [
                'id' => $pengguna->id,
                'nama' => $pengguna->name,
                'nipd' => $pengguna->nipd,
                'email' => $pengguna->email,
                'role' => $pengguna->role,
                'total_skor' => (int) Nilai::where('user_id', $pengguna->id)->sum('total_score'),
                'badge' => Badge::where('minimum_score', '<=', (int) Nilai::where('user_id', $pengguna->id)->sum('total_score'))
                    ->orderByDesc('minimum_score')->value('nama_badge') ?? 'Racik Pemula',
                'level_terakhir' => (fn() => ($n = Nilai::with('misi.tingkat')->where('user_id', $pengguna->id)->latest()->first()) ? $n->misi->tingkat->nama_level : 'Belum mulai')(),
            ],
        ]);
    }

    public function daftarLevel(): JsonResponse
    {
        return response()->json(Tingkat::withCount('misi')->orderBy('id')->get());
    }

    public function simpanLevel(Request $request): JsonResponse
    {
        $data = $request->validate([
            'nama_level' => ['required', 'string', 'max:255'],
            'deskripsi' => ['nullable', 'string'],
            'tingkat_kesulitan' => ['required', 'string', 'in:Mudah,Sedang,Sulit,Tantangan'],
        ]);

        $level = Tingkat::create($data);

        return response()->json(['pesan' => 'Level berhasil ditambahkan.', 'level' => $level], 201);
    }

    public function detailLevel(int $id): JsonResponse
    {
        return response()->json(Tingkat::with('misi.opsi')->findOrFail($id));
    }

    public function perbaruiLevel(Request $request, int $id): JsonResponse
    {
        $level = Tingkat::findOrFail($id);

        $data = $request->validate([
            'nama_level' => ['required', 'string', 'max:255'],
            'deskripsi' => ['nullable', 'string'],
            'tingkat_kesulitan' => ['required', 'string', 'in:Mudah,Sedang,Sulit,Tantangan'],
        ]);

        $level->update($data);

        return response()->json(['pesan' => 'Level berhasil diperbarui.', 'level' => $level]);
    }

    public function hapusLevel(int $id): JsonResponse
    {
        $level = Tingkat::findOrFail($id);
        $level->delete();

        return response()->json(['pesan' => 'Level berhasil dihapus.']);
    }

    public function daftarMisi(): JsonResponse
    {
        return response()->json(Misi::with('tingkat', 'opsi')->orderBy('id')->get());
    }

    public function simpanMisi(Request $request): JsonResponse
    {
        $data = $request->validate([
            'level_id' => ['required', 'exists:levels,id'],
            'nama_misi' => ['required', 'string', 'max:255'],
            'deskripsi' => ['nullable', 'string'],
            'tipe_misi' => ['required', 'string', 'in:alat,urutan,bahan,sikap,etiket'],
            'timer' => ['required', 'integer', 'min:10', 'max:600'],
            'opsi' => ['required', 'array', 'min:2'],
            'opsi.*.nama_opsi' => ['required', 'string', 'max:255'],
            'opsi.*.is_correct' => ['required', 'boolean'],
            'opsi.*.urutan_benar' => ['nullable', 'integer'],
        ]);

        $misi = Misi::create([
            'level_id' => $data['level_id'],
            'nama_misi' => $data['nama_misi'],
            'deskripsi' => $data['deskripsi'] ?? '',
            'tipe_misi' => $data['tipe_misi'],
            'timer' => $data['timer'],
        ]);

        foreach ($data['opsi'] as $item) {
            OpsiMisi::create([
                'mission_id' => $misi->id,
                'nama_opsi' => $item['nama_opsi'],
                'tipe_opsi' => $data['tipe_misi'],
                'is_correct' => $item['is_correct'],
                'urutan_benar' => $item['urutan_benar'] ?? null,
            ]);
        }

        return response()->json([
            'pesan' => 'Misi berhasil ditambahkan.',
            'misi' => $misi->load('tingkat', 'opsi'),
        ], 201);
    }

    public function detailMisi(int $id): JsonResponse
    {
        return response()->json(Misi::with('tingkat', 'opsi')->findOrFail($id));
    }

    public function perbaruiMisi(Request $request, int $id): JsonResponse
    {
        $misi = Misi::findOrFail($id);

        $data = $request->validate([
            'level_id' => ['required', 'exists:levels,id'],
            'nama_misi' => ['required', 'string', 'max:255'],
            'deskripsi' => ['nullable', 'string'],
            'tipe_misi' => ['required', 'string', 'in:alat,urutan,bahan,sikap,etiket'],
            'timer' => ['required', 'integer', 'min:10', 'max:600'],
            'opsi' => ['required', 'array', 'min:2'],
            'opsi.*.id' => ['nullable', 'exists:mission_options,id'],
            'opsi.*.nama_opsi' => ['required', 'string', 'max:255'],
            'opsi.*.is_correct' => ['required', 'boolean'],
            'opsi.*.urutan_benar' => ['nullable', 'integer'],
        ]);

        $misi->update([
            'level_id' => $data['level_id'],
            'nama_misi' => $data['nama_misi'],
            'deskripsi' => $data['deskripsi'] ?? '',
            'tipe_misi' => $data['tipe_misi'],
            'timer' => $data['timer'],
        ]);

        $existingIds = [];
        foreach ($data['opsi'] as $item) {
            if (!empty($item['id'])) {
                $opsi = OpsiMisi::find($item['id']);
                if ($opsi && $opsi->mission_id === $misi->id) {
                    $opsi->update([
                        'nama_opsi' => $item['nama_opsi'],
                        'is_correct' => $item['is_correct'],
                        'urutan_benar' => $item['urutan_benar'] ?? null,
                    ]);
                    $existingIds[] = $opsi->id;
                    continue;
                }
            }
            $opsiBaru = OpsiMisi::create([
                'mission_id' => $misi->id,
                'nama_opsi' => $item['nama_opsi'],
                'tipe_opsi' => $data['tipe_misi'],
                'is_correct' => $item['is_correct'],
                'urutan_benar' => $item['urutan_benar'] ?? null,
            ]);
            $existingIds[] = $opsiBaru->id;
        }

        OpsiMisi::where('mission_id', $misi->id)->whereNotIn('id', $existingIds)->delete();

        return response()->json([
            'pesan' => 'Misi berhasil diperbarui.',
            'misi' => $misi->load('tingkat', 'opsi'),
        ]);
    }

    public function hapusMisi(int $id): JsonResponse
    {
        $misi = Misi::findOrFail($id);
        $misi->delete();

        return response()->json(['pesan' => 'Misi berhasil dihapus.']);
    }

    public function daftarSiswa(): JsonResponse
    {
        $siswa = User::where('role', 'siswa')
            ->withSum('nilai as total_skor', 'total_score')
            ->orderBy('name')
            ->get()
            ->map(fn(User $p) => [
                'id' => $p->id,
                'name' => $p->name,
                'email' => $p->email,
                'nipd' => $p->nipd,
                'nisn' => $p->nisn,
                'total_skor' => (int) ($p->total_skor ?? 0),
                'badge' => Badge::where('minimum_score', '<=', (int) ($p->total_skor ?? 0))
                    ->orderByDesc('minimum_score')->value('nama_badge') ?? 'Racik Pemula',
                'misi_selesai' => Nilai::where('user_id', $p->id)->count(),
            ]);

        return response()->json($siswa);
    }

    public function simpanSiswa(Request $request): JsonResponse
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'unique:users,email'],
            'nipd' => ['required', 'string', 'unique:users,nipd', 'max:50'],
            'nisn' => ['nullable', 'string', 'max:50'],
            'password' => ['required', 'string', 'min:6'],
        ]);

        $siswa = User::create([
            'name' => $data['name'],
            'email' => $data['email'],
            'nipd' => $data['nipd'],
            'nisn' => $data['nisn'] ?? null,
            'password' => Hash::make($data['password']),
            'role' => 'siswa',
        ]);

        return response()->json(['pesan' => 'Siswa berhasil ditambahkan.', 'siswa' => $siswa], 201);
    }

    public function detailSiswa(int $id): JsonResponse
    {
        $siswa = User::withSum('nilai as total_skor', 'total_score')->findOrFail($id);
        return response()->json([
            'id' => $siswa->id,
            'name' => $siswa->name,
            'email' => $siswa->email,
            'nipd' => $siswa->nipd,
            'nisn' => $siswa->nisn,
            'role' => $siswa->role,
            'total_skor' => (int) ($siswa->total_skor ?? 0),
        ]);
    }

    public function perbaruiSiswa(Request $request, int $id): JsonResponse
    {
        $siswa = User::findOrFail($id);

        $data = $request->validate([
            'name' => ['required', 'string', 'max:255'],
            'email' => ['required', 'email', 'unique:users,email,' . $id],
            'nipd' => ['required', 'string', 'max:50', 'unique:users,nipd,' . $id],
            'nisn' => ['nullable', 'string', 'max:50'],
            'password' => ['nullable', 'string', 'min:6'],
        ]);

        $updateData = [
            'name' => $data['name'],
            'email' => $data['email'],
            'nipd' => $data['nipd'],
            'nisn' => $data['nisn'] ?? null,
        ];

        if (!empty($data['password'])) {
            $updateData['password'] = Hash::make($data['password']);
        }

        $siswa->update($updateData);

        return response()->json(['pesan' => 'Siswa berhasil diperbarui.', 'siswa' => $siswa]);
    }

    public function hapusSiswa(int $id): JsonResponse
    {
        $siswa = User::findOrFail($id);
        if ($siswa->role !== 'siswa') {
            return response()->json(['pesan' => 'Tidak dapat menghapus akun admin.'], 403);
        }
        $siswa->delete();

        return response()->json(['pesan' => 'Siswa berhasil dihapus.']);
    }

    public function daftarBadge(): JsonResponse
    {
        return response()->json(Badge::orderBy('minimum_score')->get());
    }

    public function simpanBadge(Request $request): JsonResponse
    {
        $data = $request->validate([
            'nama_badge' => ['required', 'string', 'max:255'],
            'deskripsi' => ['nullable', 'string'],
            'minimum_score' => ['required', 'integer', 'min:0'],
            'icon' => ['nullable', 'string', 'max:255'],
        ]);

        $badge = Badge::create($data);

        return response()->json(['pesan' => 'Badge berhasil ditambahkan.', 'badge' => $badge], 201);
    }

    public function detailBadge(int $id): JsonResponse
    {
        return response()->json(Badge::findOrFail($id));
    }

    public function perbaruiBadge(Request $request, int $id): JsonResponse
    {
        $badge = Badge::findOrFail($id);

        $data = $request->validate([
            'nama_badge' => ['required', 'string', 'max:255'],
            'deskripsi' => ['nullable', 'string'],
            'minimum_score' => ['required', 'integer', 'min:0'],
            'icon' => ['nullable', 'string', 'max:255'],
        ]);

        $badge->update($data);

        return response()->json(['pesan' => 'Badge berhasil diperbarui.', 'badge' => $badge]);
    }

    public function hapusBadge(int $id): JsonResponse
    {
        $badge = Badge::findOrFail($id);
        BadgeSiswa::where('badge_id', $id)->delete();
        $badge->delete();

        return response()->json(['pesan' => 'Badge berhasil dihapus.']);
    }

    public function daftarSemuaMisi(): JsonResponse
    {
        return response()->json(
            Misi::with('tingkat')->orderBy('level_id')->orderBy('id')->get()
        );
    }
}
