import 'package:flutter/material.dart';

import 'halaman_dashboard_siswa.dart';
import 'halaman_leaderboard.dart';

class HalamanHasil extends StatelessWidget {
  const HalamanHasil({super.key, required this.hasil});

  final Map<String, dynamic> hasil;

  @override
  Widget build(BuildContext context) {
    final nilai = hasil['nilai'];
    final lulus = nilai['status'] == 'LULUS';
    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Misi')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    lulus ? Icons.verified : Icons.refresh,
                    size: 86,
                    color: lulus ? Colors.teal : Colors.orange,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    nilai['status'],
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Skor jawaban: ${nilai['score']}'),
                  Text('Bonus waktu: ${nilai['bonus_waktu']}'),
                  Text('Penalti: ${nilai['penalti']}'),
                  const Divider(),
                  Text(
                    'Total misi: ${nilai['total_score']}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text('Total skor siswa: ${hasil['total_skor_siswa']}'),
                  Text(
                    'Badge aktif: ${hasil['badge_aktif']?['nama_badge'] ?? 'Racik Pemula'}',
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Tips: ulangi level untuk menaikkan skor dan mengejar badge berikutnya.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          FilledButton(
            onPressed: () => Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const HalamanDashboardSiswa()),
              (_) => false,
            ),
            child: const Text('Kembali ke Dashboard'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const HalamanLeaderboard()),
            ),
            child: const Text('Lihat Leaderboard'),
          ),
        ],
      ),
    );
  }
}
