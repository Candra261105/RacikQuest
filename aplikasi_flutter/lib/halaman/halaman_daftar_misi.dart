import 'package:flutter/material.dart';

import '../data/layanan_api.dart';
import 'halaman_detail_misi.dart';

class HalamanDaftarMisi extends StatelessWidget {
  const HalamanDaftarMisi({super.key, required this.level});

  final dynamic level;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(level['nama_level'])),
      body: FutureBuilder<List<dynamic>>(
        future: LayananApi().missions(level['id']),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView.builder(
            padding: const EdgeInsets.all(18),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final misi = snapshot.data![index];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(
                    misi['nama_misi'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${misi['deskripsi']}\nTimer: ${misi['timer']} detik',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.play_circle),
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
                ),
              );
            },
          );
        },
      ),
    );
  }
}
