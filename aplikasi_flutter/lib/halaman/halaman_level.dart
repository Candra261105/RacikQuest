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
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView.builder(
            padding: const EdgeInsets.all(18),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final level = snapshot.data![index];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(child: Text('${index + 1}')),
                  title: Text(
                    level['nama_level'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${level['deskripsi']}\nKesulitan: ${level['tingkat_kesulitan']}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => HalamanDaftarMisi(level: level),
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
