import 'package:flutter/material.dart';

import '../data/layanan_api.dart';
import 'halaman_detail_misi.dart';

class HalamanDaftarMisi extends StatelessWidget {
  const HalamanDaftarMisi({super.key, required this.level});

  final dynamic level;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${level['nama_level']}')),
      body: FutureBuilder<List<dynamic>>(
        future: LayananApi().missions(level['id']),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Misi belum termuat. Kembali lalu coba lagi.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada misi pada level ini.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            itemCount: snapshot.data!.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final misi = snapshot.data![index];
              return Material(
                color: const Color(0xFFFFFEFA),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HalamanDetailMisi(
                        idMisi: misi['id'],
                        daftarMisi: snapshot.data!,
                        indexMisi: index,
                      ),
                    ),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE3DFD2)),
                    ),
                    child: Row(children: [
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('MISI ${index + 1}',
                            style: const TextStyle(fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w800, color: Color(0xFFB94919))),
                          const SizedBox(height: 4),
                          Text('${misi['nama_misi']}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF193C35))),
                          const SizedBox(height: 4),
                          Text('${misi['deskripsi'] ?? ''}',
                            maxLines: 2, overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 12, color: Color(0xFF6D776F))),
                          const SizedBox(height: 8),
                          Text('Batas waktu ${misi['timer']} detik',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF164D43))),
                        ],
                      )),
                      const SizedBox(width: 10),
                      const Icon(Icons.play_circle_outline, color: Color(0xFF164D43), size: 30),
                    ]),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
