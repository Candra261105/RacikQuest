import 'package:flutter/material.dart';

import '../data/layanan_api.dart';
import '../model/pengguna_aktif.dart';

class HalamanRiwayat extends StatelessWidget {
  const HalamanRiwayat({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Permainan')),
      body: FutureBuilder<List<dynamic>>(
        future: LayananApi().history(PenggunaAktif.id),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada riwayat misi.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(18),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final item = snapshot.data![index];
              return Card(
                child: ListTile(
                  title: Text(
                    item['nama_misi'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${item['nama_level']}\n${item['tanggal']}'),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${item['skor']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(item['status']),
                    ],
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
