import 'package:flutter/material.dart';

import '../data/layanan_api.dart';
import 'halaman_main_misi.dart';

class HalamanDetailMisi extends StatelessWidget {
  const HalamanDetailMisi({
    super.key,
    required this.idMisi,
    this.daftarMisi = const [],
    this.indexMisi = 0,
  });

  final int idMisi;
  final List<dynamic> daftarMisi;
  final int indexMisi;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail Misi')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: LayananApi().mission(idMisi),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Misi belum termuat. Kembali lalu coba lagi.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final misi = snapshot.data!;
          final tipe = '${misi['tipe_misi'] ?? 'pilihan'}';
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFFEFA),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE3DFD2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('RINGKASAN MISI',
                      style: TextStyle(fontSize: 10, letterSpacing: 1.6, fontWeight: FontWeight.w800, color: Color(0xFFB94919))),
                    const SizedBox(height: 8),
                    Text(
                      '${misi['nama_misi']}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF193C35)),
                    ),
                    const SizedBox(height: 10),
                    Text('${misi['deskripsi']}', style: const TextStyle(height: 1.6, color: Color(0xFF4E5A52))),
                    const SizedBox(height: 18),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      _lencana(Icons.timer_outlined, '${misi['timer']} detik'),
                      _lencana(
                        tipe == 'urutan' ? Icons.swap_vert : Icons.checklist,
                        tipe == 'urutan' ? 'Susun urutan' : 'Pilih semua yang benar',
                      ),
                    ]),
                    const SizedBox(height: 16),
                    const Text(
                      'Misi dimulai saat kamu menekan tombol di bawah. Waktu dihitung server dan setiap percobaan hanya bisa dinilai sekali.',
                      style: TextStyle(fontSize: 12, height: 1.5, color: Color(0xFF6D776F)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => HalamanMainMisi(
                      misi: misi,
                      daftarMisi: daftarMisi,
                      indexMisi: indexMisi,
                    ),
                  ),
                ),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Mulai Kerjakan'),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _lencana(IconData ikon, String teks) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0xFFE4EEE7),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(ikon, size: 15, color: const Color(0xFF164D43)),
      const SizedBox(width: 5),
      Text(teks, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF164D43))),
    ]),
  );
}
