import 'package:flutter/material.dart';

import '../data/layanan_api.dart';

class HalamanLeaderboard extends StatelessWidget {
  const HalamanLeaderboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Peringkat Kelas')),
      body: FutureBuilder<List<dynamic>>(
        future: LayananApi().leaderboard(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Peringkat belum termuat. Coba lagi nanti.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada siswa yang terdaftar.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
            itemCount: snapshot.data!.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final item = snapshot.data![index];
              final peringkat = item['peringkat'] ?? index + 1;
              final juara = peringkat <= 3;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: peringkat == 1 ? const Color(0xFFFFF1E4) : const Color(0xFFFFFEFA),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: peringkat == 1 ? const Color(0xFFE9C7AE) : const Color(0xFFE3DFD2)),
                ),
                child: Row(children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: juara ? const Color(0xFFB94919) : const Color(0xFFE4EEE7),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('$peringkat',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: juara ? Colors.white : const Color(0xFF164D43),
                      )),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${item['nama']}',
                        style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF193C35))),
                      Text('${item['badge']}',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF6D776F))),
                    ],
                  )),
                  Text('${item['total_skor']}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFFB94919))),
                  const SizedBox(width: 4),
                  const Text('poin', style: TextStyle(fontSize: 11, color: Color(0xFF6D776F))),
                ]),
              );
            },
          );
        },
      ),
    );
  }
}
