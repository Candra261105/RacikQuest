import 'package:flutter/material.dart';

import '../data/layanan_api.dart';

class HalamanLeaderboard extends StatelessWidget {
  const HalamanLeaderboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Leaderboard Lokal')),
      body: FutureBuilder<List<dynamic>>(
        future: LayananApi().leaderboard(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView.builder(
            padding: const EdgeInsets.all(18),
            itemCount: snapshot.data!.length,
            itemBuilder: (context, index) {
              final item = snapshot.data![index];
              return Card(
                child: ListTile(
                  leading: CircleAvatar(child: Text('${item['peringkat']}')),
                  title: Text(
                    item['nama'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(item['badge']),
                  trailing: Text('${item['total_skor']} skor'),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
