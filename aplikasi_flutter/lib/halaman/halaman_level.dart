import 'package:flutter/material.dart';

import '../data/layanan_api.dart';
import 'halaman_daftar_misi.dart';

class HalamanLevel extends StatelessWidget {
  const HalamanLevel({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Level Praktikum')),
      body: FutureBuilder<List<dynamic>>(
        future: LayananApi().levels(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Level belum termuat. Kembali lalu coba lagi.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada level yang dibuka guru.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            itemCount: snapshot.data!.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final level = snapshot.data![index];
              final kesulitan = '${level['tingkat_kesulitan'] ?? 'Mudah'}';
              return Material(
                color: const Color(0xFFFFFEFA),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => HalamanDaftarMisi(level: level)),
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE3DFD2)),
                    ),
                    child: Row(children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: const Color(0xFF164D43),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text('${index + 1}',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800)),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${level['nama_level']}',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF193C35))),
                          if ('${level['deskripsi'] ?? ''}'.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text('${level['deskripsi']}',
                              maxLines: 2, overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12, color: Color(0xFF6D776F))),
                          ],
                          const SizedBox(height: 8),
                          Text('$kesulitan • ${level['misi_count'] ?? 0} misi',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFB94919))),
                        ],
                      )),
                      const Icon(Icons.chevron_right, color: Color(0xFF6D776F)),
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
