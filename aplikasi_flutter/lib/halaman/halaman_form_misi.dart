import 'package:flutter/material.dart';

import '../data/layanan_api.dart';

class HalamanFormMisi extends StatefulWidget {
  final Map<String, dynamic>? misi;
  const HalamanFormMisi({super.key, this.misi});

  @override
  State<HalamanFormMisi> createState() => _HalamanFormMisiState();
}

class _HalamanFormMisiState extends State<HalamanFormMisi> {
  final _formKey = GlobalKey<FormState>();
  final _api = LayananApi();
  late final TextEditingController _namaController;
  late final TextEditingController _deskripsiController;
  late final TextEditingController _timerController;
  int? _levelId;
  String _tipeMisi = 'alat';
  List<Map<String, dynamic>> _opsiList = [];
  List<dynamic> _levelList = [];
  bool _memuat = false;
  bool _editMode = false;

  @override
  void initState() {
    super.initState();
    _editMode = widget.misi != null;
    _namaController = TextEditingController(text: widget.misi?['nama_misi'] ?? '');
    _deskripsiController = TextEditingController(text: widget.misi?['deskripsi'] ?? '');
    _timerController = TextEditingController(text: '');
    if (widget.misi != null) {
      _levelId = widget.misi!['level_id'];
      _tipeMisi = widget.misi!['tipe_misi'] ?? 'alat';
      final opsi = widget.misi!['opsi'] as List<dynamic>? ?? [];
      _opsiList = opsi.map((o) => Map<String, dynamic>.from(o)).toList();
    } else {
      _opsiList = [
        {'nama_opsi': '', 'is_correct': true, 'urutan_benar': null, 'id': null},
        {'nama_opsi': '', 'is_correct': false, 'urutan_benar': null, 'id': null},
      ];
    }
    _muatLevel();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _deskripsiController.dispose();
    _timerController.dispose();
    super.dispose();
  }

  Future<void> _muatLevel() async {
    try {
      _levelList = await _api.levels();
      if (!_editMode && _levelList.isNotEmpty && _levelId == null) {
        _levelId = _levelList[0]['id'];
      }
      if (mounted) setState(() {});
    } catch (_) {}
  }

  void _tambahOpsi() {
    setState(() {
      _opsiList.add({'nama_opsi': '', 'is_correct': false, 'urutan_benar': null, 'id': null});
    });
  }

  void _hapusOpsi(int index) {
    if (_opsiList.length <= 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Minimal 2 opsi.')),
      );
      return;
    }
    setState(() => _opsiList.removeAt(index));
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_levelId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih level terlebih dahulu.')),
      );
      return;
    }
    for (var i = 0; i < _opsiList.length; i++) {
      if ((_opsiList[i]['nama_opsi'] as String).trim().isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Opsi  tidak boleh kosong.')),
        );
        return;
      }
    }
    setState(() => _memuat = true);
    try {
      final opsiData = _opsiList.map((o) => {
        if (o['id'] != null) 'id': o['id'],
        'nama_opsi': (o['nama_opsi'] as String).trim(),
        'is_correct': o['is_correct'] ?? false,
        if (_tipeMisi == 'urutan') 'urutan_benar': _opsiList.indexOf(o) + 1,
      }).toList();

      final data = {
        'level_id': _levelId,
        'nama_misi': _namaController.text.trim(),
        'deskripsi': _deskripsiController.text.trim(),
        'tipe_misi': _tipeMisi,
        'timer': int.tryParse(_timerController.text) ?? 60,
        'opsi': opsiData,
      };

      if (_editMode) {
        await _api.adminPerbaruiMisi(widget.misi!['id'], data);
      } else {
        await _api.adminSimpanMisi(data);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_editMode ? 'Misi berhasil diperbarui.' : 'Misi berhasil ditambahkan.')),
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
      appBar: AppBar(title: Text(_editMode ? 'Edit Misi' : 'Tambah Misi')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<int>(
                value: _levelId,
                decoration: const InputDecoration(
                  labelText: 'Level',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
                items: _levelList.map<DropdownMenuItem<int>>((l) => DropdownMenuItem<int>(
                  value: l['id'] as int?,
                  child: Text(l['nama_level'] as String),
                )).toList(),
                onChanged: (v) => setState(() => _levelId = v),
                validator: (v) => v == null ? 'Pilih level' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _namaController,
                decoration: const InputDecoration(
                  labelText: 'Nama Misi',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama misi wajib diisi' : null,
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
                value: _tipeMisi,
                decoration: const InputDecoration(
                  labelText: 'Tipe Misi',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'alat', child: Text('Alat')),
                  DropdownMenuItem(value: 'urutan', child: Text('Urutan')),
                  DropdownMenuItem(value: 'bahan', child: Text('Bahan')),
                  DropdownMenuItem(value: 'sikap', child: Text('Sikap')),
                  DropdownMenuItem(value: 'etiket', child: Text('Etiket')),
                ],
                onChanged: (v) => setState(() => _tipeMisi = v!),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _timerController,
                decoration: const InputDecoration(
                  labelText: 'Timer (detik)',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Timer wajib diisi';
                  final n = int.tryParse(v);
                  if (n == null || n < 10 || n > 600) return 'Timer antara 10-600 detik';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Opsi Jawaban',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  TextButton.icon(
                    onPressed: _tambahOpsi,
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Tambah Opsi'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ..._opsiList.asMap().entries.map((entry) {
                final i = entry.key;
                final opsi = entry.value;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    child: Row(
                      children: [
                        if (_tipeMisi == 'urutan')
                          Container(
                            padding: const EdgeInsets.all(8),
                            child: Text(
                              '',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Color(0xFF13A085),
                              ),
                            ),
                          ),
                        Expanded(
                          child: TextFormField(
                            initialValue: opsi['nama_opsi'] ?? '',
                            decoration: InputDecoration(
                              hintText: 'Opsi ',
                              filled: true,
                              border: const OutlineInputBorder(),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            ),
                            onChanged: (v) => opsi['nama_opsi'] = v,
                          ),
                        ),
                        if (_tipeMisi != 'urutan') ...[
                          const SizedBox(width: 8),
                          Checkbox(
                            value: opsi['is_correct'] ?? false,
                            onChanged: (v) => setState(() => opsi['is_correct'] = v),
                            activeColor: const Color(0xFF13A085),
                          ),
                        ],
                        IconButton(
                          icon: const Icon(Icons.remove_circle, color: Colors.red, size: 20),
                          onPressed: () => _hapusOpsi(i),
                        ),
                      ],
                    ),
                  ),
                );
              }),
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
                  _memuat ? 'Menyimpan...' : (_editMode ? 'Perbarui Misi' : 'Tambah Misi'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
