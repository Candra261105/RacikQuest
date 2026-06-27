import 'package:flutter/material.dart';

import '../data/layanan_api.dart';

class HalamanFormSiswa extends StatefulWidget {
  final Map<String, dynamic>? siswa;
  const HalamanFormSiswa({super.key, this.siswa});

  @override
  State<HalamanFormSiswa> createState() => _HalamanFormSiswaState();
}

class _HalamanFormSiswaState extends State<HalamanFormSiswa> {
  final _formKey = GlobalKey<FormState>();
  final _api = LayananApi();
  late final TextEditingController _namaController;
  late final TextEditingController _emailController;
  late final TextEditingController _nipdController;
  late final TextEditingController _nisnController;
  late final TextEditingController _passwordController;
  bool _memuat = false;
  bool _editMode = false;

  @override
  void initState() {
    super.initState();
    _editMode = widget.siswa != null;
    _namaController = TextEditingController(text: widget.siswa?['name'] ?? '');
    _emailController = TextEditingController(text: widget.siswa?['email'] ?? '');
    _nipdController = TextEditingController(text: widget.siswa?['nipd'] ?? '');
    _nisnController = TextEditingController(text: widget.siswa?['nisn'] ?? '');
    _passwordController = TextEditingController();
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _nipdController.dispose();
    _nisnController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _memuat = true);
    try {
      final data = {
        'name': _namaController.text.trim(),
        'email': _emailController.text.trim(),
        'nipd': _nipdController.text.trim(),
        'nisn': _nisnController.text.trim(),
        if (!_editMode || _passwordController.text.isNotEmpty)
          'password': _passwordController.text,
      };
      if (_editMode) {
        await _api.adminPerbaruiSiswa(widget.siswa!['id'], data);
      } else {
        await _api.adminSimpanSiswa(data);
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(_editMode ? 'Siswa berhasil diperbarui.' : 'Siswa berhasil ditambahkan.')),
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
      appBar: AppBar(title: Text(_editMode ? 'Edit Siswa' : 'Tambah Siswa')),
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
                  labelText: 'Nama Lengkap',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
                  if (!v.contains('@')) return 'Email tidak valid';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nipdController,
                decoration: const InputDecoration(
                  labelText: 'NIPD',
                  hintText: 'Nomor Induk Peserta Didik',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'NIPD wajib diisi' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _nisnController,
                decoration: const InputDecoration(
                  labelText: 'NISN (opsional)',
                  filled: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: _editMode ? 'Password Baru (kosongkan jika tidak diubah)' : 'Password',
                  filled: true,
                  border: const OutlineInputBorder(),
                ),
                validator: (v) {
                  if (!_editMode && (v == null || v.trim().isEmpty)) {
                    return 'Password wajib diisi';
                  }
                  if (v != null && v.isNotEmpty && v.length < 6) {
                    return 'Password minimal 6 karakter';
                  }
                  return null;
                },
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
                    : Icon(_editMode ? Icons.save : Icons.person_add),
                label: Text(
                  _memuat ? 'Menyimpan...' : (_editMode ? 'Perbarui Siswa' : 'Tambah Siswa'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
