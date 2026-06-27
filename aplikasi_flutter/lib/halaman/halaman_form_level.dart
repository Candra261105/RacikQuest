import 'package:flutter/material.dart';

import '../data/layanan_api.dart';

class HalamanFormLevel extends StatefulWidget {
  final Map<String, dynamic>? level;
  const HalamanFormLevel({super.key, this.level});

  @override
  State<HalamanFormLevel> createState() => _HalamanFormLevelState();
}

class _HalamanFormLevelState extends State<HalamanFormLevel> {
  final _formKey = GlobalKey<FormState>();
  final _api = LayananApi();
  late final TextEditingController _namaController;
  late final TextEditingController _deskripsiController;
  String _kesulitan = 'Mudah';
  bool _memuat = false;
  bool _editMode = false;

  @override
  void initState() {
    super.initState();
    _editMode = widget.level != null;
    _namaController = TextEditingController(
      text: widget.level?['nama_level'] ?? '',
    );
    _deskripsiController = TextEditingController(
      text: widget.level?['deskripsi'] ?? '',
    );
    if (widget.level != null) {
      _kesulitan = widget.level!['tingkat_kesulitan'] ?? 'Mudah';
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _memuat = true);
    try {
      final data = {
        'nama_level': _namaController.text.trim(),
        'deskripsi': _deskripsiController.text.trim(),
        'tingkat_kesulitan': _kesulitan,
      };
      if (_editMode) {
        await _api.adminPerbaruiLevel(widget.level!['id'], data);
      } else {
        await _api.adminSimpanLevel(data);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_editMode ? 'Level berhasil diperbarui.' : 'Level berhasil ditambahkan.')),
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
      appBar: AppBar(
        title: Text(_editMode ? 'Edit Level' : 'Tambah Level'),
      ),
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
                  labelText: 'Nama Level',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama level wajib diisi' : null,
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
              DropdownButtonFormField<String>(
                value: _kesulitan,
                decoration: const InputDecoration(
                  labelText: 'Tingkat Kesulitan',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Mudah', child: Text('Mudah')),
                  DropdownMenuItem(value: 'Sedang', child: Text('Sedang')),
                  DropdownMenuItem(value: 'Sulit', child: Text('Sulit')),
                  DropdownMenuItem(value: 'Tantangan', child: Text('Tantangan')),
                ],
                onChanged: (v) => setState(() => _kesulitan = v!),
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
                label: Text(_memuat ? 'Menyimpan...' : (_editMode ? 'Perbarui Level' : 'Tambah Level')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
