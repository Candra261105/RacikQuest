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

  void _logout() {
    PenggunaAktif.keluar();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HalamanLogin()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Siswa'),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _dashboard,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF13A085), Color(0xFF58C9B9)],
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, ${data['nama']}!',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Selesaikan misi secara beruntun. Benar atau salah, kamu akan lanjut ke pertanyaan berikutnya.',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              KotakInfo(
                judul: 'Total Skor',
                isi: '${data['total_skor']}',
                ikon: Icons.stars,
              ),
              KotakInfo(
                judul: 'Badge Aktif',
                isi: '${data['badge']}',
                ikon: Icons.workspace_premium,
              ),
              KotakInfo(
                judul: 'Level Terakhir',
                isi: '${data['level_terakhir']}',
                ikon: Icons.flag,
              ),
              FutureBuilder<Map<String, dynamic>>(
                future: _progress,
                builder: (context, progressSnapshot) {
                  if (!progressSnapshot.hasData) {
                    return const SizedBox.shrink();
                  }
                  final progress = progressSnapshot.data!;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Progres Belajar',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: (progress['persentase'] as num) / 100,
                            minHeight: 10,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            '${progress['misi_selesai']} dari ${progress['total_misi']} misi dicoba | Akurasi ${progress['akurasi']}%',
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HalamanLevel()),
                ),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Mulai Misi'),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HalamanRiwayat()),
                ),
                icon: const Icon(Icons.history),
                label: const Text('Riwayat'),
              ),
              OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const HalamanLeaderboard()),
                ),
                icon: const Icon(Icons.leaderboard),
                label: const Text('Leaderboard'),
              ),
            ],
          );
        },
      ),
    );
  }
}
