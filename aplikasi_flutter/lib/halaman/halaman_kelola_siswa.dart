import 'package:flutter/material.dart';

import '../data/layanan_api.dart';
import 'halaman_form_siswa.dart';

class HalamanKelolaSiswa extends StatefulWidget {
  const HalamanKelolaSiswa({super.key});

  @override
  State<HalamanKelolaSiswa> createState() => _HalamanKelolaSiswaState();
}

class _HalamanKelolaSiswaState extends State<HalamanKelolaSiswa> {
  final _api = LayananApi();
  List<dynamic> _siswaList = [];
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    setState(() => _memuat = true);
    try {
      _siswaList = await _api.adminStudents();
    } catch (_) {}
    if (mounted) setState(() => _memuat = false);
  }

  Future<void> _hapus(int id) async {
    try {
      await _api.adminHapusSiswa(id);
      _muatData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Siswa berhasil dihapus.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Siswa')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HalamanFormSiswa()),
          );
          _muatData();
        },
        child: const Icon(Icons.person_add),
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _muatData,
              child: _siswaList.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('Belum ada siswa.')),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _siswaList.length,
                      itemBuilder: (context, index) {
                        final s = _siswaList[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF13A085).withAlpha(30),
                              child: Text(
                                (s['name'] as String)[0].toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF13A085),
                                ),
                              ),
                            ),
                            title: Text(
                              s['name'],
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              'NIPD: \n  |  Skor:   |  Badge: ',
                            ),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => HalamanFormSiswa(siswa: s),
                                      ),
                                    );
                                    _muatData();
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _konfirmasiHapus(s['id']),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }

  void _konfirmasiHapus(int id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Siswa'),
        content: const Text('Yakin ingin menghapus siswa ini? Semua data nilai dan jawaban akan ikut terhapus.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _hapus(id);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }
}
