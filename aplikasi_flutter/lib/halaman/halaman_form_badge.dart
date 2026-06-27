import 'package:flutter/material.dart';

import '../data/layanan_api.dart';

class HalamanFormBadge extends StatefulWidget {
  final Map<String, dynamic>? badge;
  const HalamanFormBadge({super.key, this.badge});

  @override
  State<HalamanFormBadge> createState() => _HalamanFormBadgeState();
}

class _HalamanFormBadgeState extends State<HalamanFormBadge> {
  final _formKey = GlobalKey<FormState>();
  final _api = LayananApi();
  late final TextEditingController _namaController;
  late final TextEditingController _deskripsiController;
  late final TextEditingController _skorController;
  late final TextEditingController _iconController;
  bool _memuat = false;
  bool _editMode = false;

  @override
  void initState() {
    super.initState();
    _editMode = widget.badge != null;
    _namaController = TextEditingController(text: widget.badge?['nama_badge'] ?? '');
    _deskripsiController = TextEditingController(text: widget.badge?['deskripsi'] ?? '');
    _skorController = TextEditingController(text: '');
    _iconController = TextEditingController(text: widget.badge?['icon'] ?? '');
  }

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    _skorController.dispose();
    _iconController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _memuat = true);
    try {
      final data = {
        'nama_badge': _namaController.text.trim(),
        'deskripsi': _deskripsiController.text.trim(),
        'minimum_score': int.tryParse(_skorController.text) ?? 0,
        'icon': _iconController.text.trim(),
      };
      if (_editMode) {
        await _api.adminPerbaruiBadge(widget.badge!['id'], data);
      } else {
        await _api.adminSimpanBadge(data);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_editMode ? 'Badge berhasil diperbarui.' : 'Badge berhasil ditambahkan.')),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_editMode ? 'Edit Badge' : 'Tambah Badge')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Badge',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama badge wajib diisi' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _deskripsiController,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _skorController,
                decoration: const InputDecoration(
                  labelText: 'Minimum Skor',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Minimum skor wajib diisi';
                  final n = int.tryParse(v);
                  if (n == null || n < 0) return 'Masukkan angka positif';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _iconController,
                decoration: const InputDecoration(
                  labelText: 'Icon (opsional)',
                  hintText: 'pemula, asisten, terampil, master, legenda',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _memuat ? null : _simpan,
                icon: _memuat
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(_editMode ? Icons.save : Icons.add),
                label: Text(
                  _memuat ? 'Menyimpan...' : (_editMode ? 'Perbarui Badge' : 'Tambah Badge'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
