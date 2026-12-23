import 'package:flutter/material.dart';

import '../data/layanan_api.dart';
import '../komponen/kotak_info.dart';
import '../model/pengguna_aktif.dart';
import 'halaman_login.dart';
import 'halaman_leaderboard.dart';
import 'halaman_level.dart';
import 'halaman_riwayat.dart';

class HalamanDashboardSiswa extends StatefulWidget {
  const HalamanDashboardSiswa({super.key});

  @override
  State<HalamanDashboardSiswa> createState() => _HalamanDashboardSiswaState();
}

class _HalamanDashboardSiswaState extends State<HalamanDashboardSiswa> {
  final _api = LayananApi();
  late Future<Map<String, dynamic>> _dashboard;
  late Future<Map<String, dynamic>> _progress;

  @override
  void initState() {
    super.initState();
    _dashboard = _api.dashboardSiswa(PenggunaAktif.id);
    _progress = _api.progressSiswa(PenggunaAktif.id);
  }

  void _muatUlang() {
    setState(() {
      _dashboard = _api.dashboardSiswa(PenggunaAktif.id);
      _progress = _api.progressSiswa(PenggunaAktif.id);
    });
  }

  Future<void> _logout() async {
    try {
      await _api.logout();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logout belum berhasil. Periksa koneksi lalu coba lagi.')),
        );
      }
      return;
    }
    if (!mounted) return;
    PenggunaAktif.keluar();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HalamanLogin()),
      (_) => false,
    );
  }

  Widget _kepala(Map<String, dynamic> data) => Container(
    height: 196,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
    child: Stack(fit: StackFit.expand, children: [
      Image.asset('assets/images/laboratorium.jpg', fit: BoxFit.cover),
      const ColoredBox(color: Color(0xB3163F3A)),
      Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('RUANG PRAKTIKUM DIGITAL',
              style: TextStyle(color: Color(0xFFFFB78E), fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w800)),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Halo, ${data['nama']}.',
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                const Text('Satu misi lagi untuk memahami alat dan bahan dengan lebih teliti.',
                  style: TextStyle(color: Color(0xFFE5F1E9), fontSize: 12, height: 1.5)),
              ],
            ),
          ],
        ),
      ),
    ]),
  );

  Widget _progres(Map<String, dynamic> progress) {
    final persentase = ((progress['persentase'] as num?) ?? 0).clamp(0, 100);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEFA),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE3DFD2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Progres Belajar',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF193C35))),
              Text('$persentase%',
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFFB94919))),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: persentase / 100,
              minHeight: 8,
              backgroundColor: const Color(0xFFE4EEE7),
              color: const Color(0xFF164D43),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${progress['misi_selesai']} dari ${progress['total_misi']} misi dicoba • Akurasi ${progress['akurasi']}%',
            style: const TextStyle(fontSize: 12, color: Color(0xFF6D776F)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Siswa'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout), tooltip: 'Logout'),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _dashboard,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: TextButton(
              onPressed: _muatUlang,
              child: const Text('Data belum termuat. Coba lagi'),
            ));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!;
          return LayoutBuilder(builder: (context, constraints) {
            final lebar = constraints.maxWidth >= 800;
            final kartuSkor = [
              KotakInfo(judul: 'TOTAL SKOR', isi: '${data['total_skor']} poin', ikon: Icons.stars_outlined),
              KotakInfo(judul: 'BADGE AKTIF', isi: '${data['badge']}', ikon: Icons.workspace_premium_outlined),
              KotakInfo(judul: 'LEVEL TERAKHIR', isi: '${data['level_terakhir']}', ikon: Icons.flag_outlined),
            ];
            final tombolMulai = FilledButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HalamanLevel()),
              ),
              icon: const Icon(Icons.play_arrow_rounded),
              label: const Text('Mulai Misi'),
            );
            final tombolRiwayat = OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HalamanRiwayat()),
              ),
              icon: const Icon(Icons.history, size: 18),
              label: const Text('Riwayat'),
            );
            final tombolPeringkat = OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const HalamanLeaderboard()),
              ),
              icon: const Icon(Icons.leaderboard_outlined, size: 18),
              label: const Text('Peringkat'),
            );
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(18, 8, 18, lebar ? 32 : 28),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _kepala(data),
                      const SizedBox(height: 16),
                      if (lebar)
                        Row(children: [
                          for (var i = 0; i < kartuSkor.length; i++) ...[
                            if (i > 0) const SizedBox(width: 10),
                            Expanded(child: kartuSkor[i]),
                          ],
                        ])
                      else
                        ...kartuSkor,
                      const SizedBox(height: 6),
                      FutureBuilder<Map<String, dynamic>>(
                        future: _progress,
                        builder: (context, progressSnapshot) {
                          if (!progressSnapshot.hasData) return const SizedBox.shrink();
                          return _progres(progressSnapshot.data!);
                        },
                      ),
                      const SizedBox(height: 20),
                      if (lebar)
                        Row(children: [
                          Expanded(child: tombolMulai),
                          const SizedBox(width: 10),
                          Expanded(child: tombolRiwayat),
                          const SizedBox(width: 10),
                          Expanded(child: tombolPeringkat),
                        ])
                      else ...[
                        tombolMulai,
                        const SizedBox(height: 10),
                        Row(children: [
                          Expanded(child: tombolRiwayat),
                          const SizedBox(width: 10),
                          Expanded(child: tombolPeringkat),
                        ]),
                      ],
                    ],
                  ),
                ),
              ),
            );
          });
        },
      ),
    );
  }
}
