import 'package:flutter/material.dart';

import '../data/layanan_api.dart';
import 'halaman_form_badge.dart';

class HalamanKelolaBadge extends StatefulWidget {
  const HalamanKelolaBadge({super.key});

  @override
  State<HalamanKelolaBadge> createState() => _HalamanKelolaBadgeState();
}

class _HalamanKelolaBadgeState extends State<HalamanKelolaBadge> {
  final _api = LayananApi();
  List<dynamic> _badgeList = [];
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    setState(() => _memuat = true);
    try {
      _badgeList = await _api.adminBadges();
    } catch (_) {}
    if (mounted) setState(() => _memuat = false);
  }

  Future<void> _hapus(int id) async {
    try {
      await _api.adminHapusBadge(id);
      _muatData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Badge berhasil dihapus.')),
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
      appBar: AppBar(title: const Text('Kelola Badge')),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const HalamanFormBadge()),
          );
          _muatData();
        },
        child: const Icon(Icons.add),
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _muatData,
              child: _badgeList.isEmpty
                  ? ListView(
                      children: const [
                        SizedBox(height: 100),
                        Center(child: Text('Belum ada badge.')),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: _badgeList.length,
                      itemBuilder: (context, index) {
                        final badge = _badgeList[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFFFF9800).withAlpha(30),
                              child: const Icon(
                                Icons.emoji_events,
                                color: Color(0xFFFF9800),
                              ),
                            ),
                            title: Text(
                              badge['nama_badge'],
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              'Min. skor:   |  ',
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
                                        builder: (_) => HalamanFormBadge(badge: badge),
                                      ),
                                    );
                                    _muatData();
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _konfirmasiHapus(badge['id']),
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
        title: const Text('Hapus Badge'),
        content: const Text('Yakin ingin menghapus badge ini?'),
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
