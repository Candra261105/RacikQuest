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
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final misi = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        misi['nama_misi'],
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(misi['deskripsi']),
                      const SizedBox(height: 10),
                      LinearProgressIndicator(
                        value: 1,
                        minHeight: 9,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Tipe misi: ${misi['tipe_misi']} | Timer: ${misi['timer']} detik',
                      ),
                    ],
                  ),
                ),
              ),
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
                icon: const Icon(Icons.rocket_launch),
                label: const Text('Kerjakan Misi'),
              ),
            ],
          );
        },
      ),
    );
  }
}
