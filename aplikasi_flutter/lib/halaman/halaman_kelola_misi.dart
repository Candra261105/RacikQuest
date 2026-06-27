import 'package:flutter/material.dart';

import '../data/layanan_api.dart';
import 'halaman_form_misi.dart';

class HalamanKelolaMisi extends StatefulWidget {
  const HalamanKelolaMisi({super.key});

  @override
  State<HalamanKelolaMisi> createState() => _HalamanKelolaMisiState();
}

class _HalamanKelolaMisiState extends State<HalamanKelolaMisi> {
  final _api = LayananApi();
  List<dynamic> _misiList = [];
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    setState(() => _memuat = true);
    try {
      _misiList = await _api.adminMissions();
    } catch (_) {}
    if (mounted) setState(() => _memuat = false);
  }

  Future<void> _hapus(int id) async {
    try {
      await _api.adminHapusMisi(id);
      _muatData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Misi berhasil dihapus.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  IconData _iconTipe(String tipe) {
    switch (tipe) {
      case 'alat':
        return Icons.build;
      case 'urutan':
        return Icons.reorder;
      case 'bahan':
        return Icons.science;
      case 'sikap':
        return Icons.psychology;
      case 'etiket':
        return Icons.label;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Misi')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HalamanFormMisi()),
          );
          _muatData();
        },
        child: const Icon(Icons.add),
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _muatData,
              child: _misiList.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('Belum ada misi.')),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _misiList.length,
                      itemBuilder: (context, index) {
                        final misi = _misiList[index];
                        final namaLevel = (misi['tingkat'] as Map<String, dynamic>?)?['nama_level'] ?? 'Tanpa Level';
                        final opsiCount = (misi['opsi'] as List<dynamic>?)?.length ?? 0;
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF13A085).withAlpha(30),
                              child: Icon(
                                _iconTipe(misi['tipe_misi'] ?? ''),
                                color: const Color(0xFF13A085),
                                size: 22,
                              ),
                            ),
                            title: Text(
                              misi['nama_misi'],
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              '$namaLevel  |  ${misi['tipe_misi']}  |  $opsiCount opsi  |  ${misi['timer']}s',
                            ),
                            isThreeLine: false,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => HalamanFormMisi(misi: misi),
                                      ),
                                    );
                                    _muatData();
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _konfirmasiHapus(misi['id']),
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
        title: const Text('Hapus Misi'),
        content: const Text('Yakin ingin menghapus misi ini?'),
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
