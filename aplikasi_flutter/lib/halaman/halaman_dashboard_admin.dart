import 'package:flutter/material.dart';

import '../data/layanan_api.dart';

class HalamanDashboardAdmin extends StatelessWidget {
  const HalamanDashboardAdmin({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard Admin/Guru')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: LayananApi().adminDashboard(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final siswa = List<dynamic>.from(snapshot.data!['siswa']);
          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Text(
                'Ringkasan Kelas',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Card(
                child: ListTile(
                  title: const Text('Jumlah Siswa'),
                  trailing: Text('${snapshot.data!['jumlah_siswa']}'),
                ),
              ),
              Card(
                child: ListTile(
                  title: const Text('Total Misi Dikerjakan'),
                  trailing: Text('${snapshot.data!['jumlah_misi_dikerjakan']}'),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Daftar Siswa',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              ...siswa.map(
                (item) => Card(
                  child: ListTile(
                    title: Text(
                      item['nama_siswa'],
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Badge: ${item['badge']}\nLevel terakhir: ${item['level_terakhir']}',
                    ),
                    isThreeLine: true,
                    trailing: Text('${item['total_skor']}'),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
