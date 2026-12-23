import 'package:flutter/material.dart';

import 'halaman_dashboard_siswa.dart';
import 'halaman_leaderboard.dart';

class HalamanHasil extends StatelessWidget {
  const HalamanHasil({super.key, required this.hasil});

  final Map<String, dynamic> hasil;

  @override
  Widget build(BuildContext context) {
    final nilai = hasil['nilai'] as Map<String, dynamic>;
    final lulus = nilai['status'] == 'LULUS';
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Misi')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF164D43),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Icon(
                  lulus ? Icons.verified_outlined : Icons.replay_circle_filled_outlined,
                  size: 60,
                  color: const Color(0xFFFFB78E),
                ),
                const SizedBox(height: 10),
                Text(
                  '${nilai['status']}',
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Total skor misi ini: ${nilai['total_score']} poin',
                  style: const TextStyle(color: Color(0xFFDCEBE2), fontSize: 13),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFFFFEFA),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE3DFD2)),
            ),
            child: Column(
              children: [
                _baris('Skor jawaban', '${nilai['score']}'),
                _baris('Bonus waktu', '+${nilai['bonus_waktu']}'),
                _baris('Penalti', '-${nilai['penalti']}'),
                const Divider(height: 24),
                _baris('Total skor siswa', '${hasil['total_skor_siswa']} poin', tebal: true),
                _baris('Badge aktif', '${hasil['badge_aktif']?['nama_badge'] ?? 'Racik Pemula'}'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Skor total menghitung nilai terbaik dari setiap misi, sehingga mengulang misi dapat memperbaiki nilai tanpa menggelembungkan peringkat.',
            style: TextStyle(fontSize: 12, height: 1.5, color: Color(0xFF6D776F)),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HalamanDashboardSiswa()),
              (_) => false,
            ),
            child: const Text('Kembali ke Dashboard'),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HalamanLeaderboard()),
            ),
            child: const Text('Lihat Peringkat'),
          ),
        ],
      ),
    );
  }

  Widget _baris(String label, String nilai, {bool tebal = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(color: const Color(0xFF4E5A52), fontWeight: tebal ? FontWeight.w700 : FontWeight.w400)),
        Text(nilai, style: TextStyle(fontWeight: tebal ? FontWeight.w800 : FontWeight.w600, color: const Color(0xFF193C35))),
      ],
    ),
  );
}
