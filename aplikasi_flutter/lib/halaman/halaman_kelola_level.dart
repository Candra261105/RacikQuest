import 'package:flutter/material.dart';

import '../data/layanan_api.dart';
import 'halaman_form_level.dart';

class HalamanKelolaLevel extends StatefulWidget {
  const HalamanKelolaLevel({super.key});

  @override
  State<HalamanKelolaLevel> createState() => _HalamanKelolaLevelState();
}

class _HalamanKelolaLevelState extends State<HalamanKelolaLevel> {
  final _api = LayananApi();
  List<dynamic> _levelList = [];
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    setState(() => _memuat = true);
    try {
      _levelList = await _api.adminLevels();
    } catch (_) {}
    if (mounted) setState(() => _memuat = false);
  }

  Future<void> _hapus(int id) async {
    try {
      await _api.adminHapusLevel(id);
      _muatData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Level berhasil dihapus.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  String _warnaKesulitan(String tingkat) {
    switch (tingkat) {
      case 'Mudah':
        return '0xFF4CAF50';
      case 'Sedang':
        return '0xFFFF9800';
      case 'Sulit':
        return '0xFFF44336';
      case 'Tantangan':
        return '0xFF9C27B0';
      default:
        return '0xFF757575';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Level')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HalamanFormLevel()),
          );
          _muatData();
        },
        child: const Icon(Icons.add),
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _muatData,
              child: _levelList.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('Belum ada level.')),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _levelList.length,
                      itemBuilder: (context, index) {
                        final level = _levelList[index];
                        final warnaKesulitan = int.parse(
                          _warnaKesulitan(level['tingkat_kesulitan']),
                        );
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Color(warnaKesulitan).withAlpha(30),
                              child: Text(
                                '',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Color(warnaKesulitan),
                                ),
                              ),
                            ),
                            title: Text(
                              level['nama_level'],
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              '  |   misi',
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () async {
                                    await Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => HalamanFormLevel(level: level),
                                      ),
                                    );
                                    _muatData();
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _konfirmasiHapus(level['id']),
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
        title: const Text('Hapus Level'),
        content: const Text('Yakin ingin menghapus level ini? Semua misi di dalamnya juga akan dihapus.'),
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
