import 'package:flutter/material.dart';

import '../data/layanan_api.dart';
import '../model/pengguna_aktif.dart';
import 'halaman_dashboard_admin.dart';
import 'halaman_dashboard_siswa.dart';

class HalamanLogin extends StatefulWidget {
  const HalamanLogin({super.key});

  @override
  State<HalamanLogin> createState() => _HalamanLoginState();
}

class _HalamanLoginState extends State<HalamanLogin> {
  final _form = GlobalKey<FormState>();
  final _identitas = TextEditingController();
  final _password = TextEditingController();
  final _api = LayananApi();
  bool _siswa = true;
  bool _memuat = false;
  String? _error;

  @override
  void dispose() {
    _identitas.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (!_form.currentState!.validate()) return;
    setState(() { _memuat = true; _error = null; });
    try {
      final hasil = _siswa
          ? await _api.loginSiswa(_identitas.text.trim(), _password.text)
          : await _api.login(_identitas.text.trim(), _password.text);
      PenggunaAktif.data = Map<String, dynamic>.from(hasil['pengguna']);
      if (!mounted) return;
      Navigator.pushReplacement(context, MaterialPageRoute(
        builder: (_) => PenggunaAktif.role == 'admin'
            ? const HalamanDashboardAdmin() : const HalamanDashboardSiswa(),
      ));
    } catch (_) {
      if (mounted) setState(() => _error = 'Belum bisa masuk. Periksa identitas, kata sandi, dan koneksi.');
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Widget _sampul(bool lebar) {
    final konten = Padding(
      padding: EdgeInsets.all(lebar ? 40 : 24),
      child: Column(
        mainAxisSize: lebar ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [
            Icon(Icons.science_outlined, color: Color(0xFFFFA66B), size: 30),
            SizedBox(width: 10),
            Text('RacikQuest', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 21)),
          ]),
          if (lebar) const Spacer() else const SizedBox(height: 40),
          Text('Belajar serius.\nMain dengan rasa\npenasaran.',
            style: TextStyle(fontSize: lebar ? 46 : 26, height: 1.15, color: Colors.white, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          const Text('Satu misi kecil, satu langkah lebih terampil.',
            style: TextStyle(color: Color(0xFFE5F1E9), height: 1.6)),
          if (lebar) ...[
            const SizedBox(height: 40),
            const Divider(color: Colors.white30),
            const SizedBox(height: 20),
            const Text('ALAT  /  BAHAN  /  KETELITIAN',
              style: TextStyle(color: Color(0xFFFFB78E), letterSpacing: 2, fontSize: 11, fontWeight: FontWeight.w800)),
          ],
        ],
      ),
    );
    final latar = [
      Positioned.fill(child: Image.asset('assets/images/laboratorium.jpg', fit: BoxFit.cover)),
      const Positioned.fill(child: ColoredBox(color: Color(0xBF123C38))),
    ];
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: lebar
          ? SizedBox(height: 660, child: Stack(children: [latar[0], latar[1], konten]))
          : Stack(children: [...latar, konten]),
    );
  }

  Widget _formulir() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
    child: Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('LAB BELAJAR DIGITAL', style: TextStyle(fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w800, color: Color(0xFF9C4A22))),
      const SizedBox(height: 14),
      const Text('Siap untuk\nmisi berikutnya?', style: TextStyle(fontSize: 34, height: 1.2, fontWeight: FontWeight.w800)),
      const SizedBox(height: 12),
      const Text('Masuk ke ruang belajarmu. Progres dan pencapaian tersimpan di akunmu.',
        style: TextStyle(color: Color(0xFF68736D), height: 1.7)),
      const SizedBox(height: 28),
      Row(children: [
        for (final siswa in [true, false])
          Expanded(child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: OutlinedButton(
              onPressed: _memuat ? null : () => setState(() { _siswa = siswa; _identitas.clear(); _password.clear(); _error = null; }),
              style: OutlinedButton.styleFrom(
                backgroundColor: _siswa == siswa ? const Color(0xFFDAE9E1) : Colors.transparent,
              ),
              child: Text(siswa ? 'Siswa' : 'Guru / Admin'),
            ),
          )),
      ]),
      const SizedBox(height: 22),
      TextFormField(
        controller: _identitas,
        enabled: !_memuat,
        keyboardType: _siswa ? TextInputType.text : TextInputType.emailAddress,
        textInputAction: TextInputAction.next,
        decoration: InputDecoration(labelText: _siswa ? 'NIPD' : 'Email', prefixIcon: const Icon(Icons.person_outline)),
        validator: (value) => value == null || value.trim().isEmpty ? 'Identitas wajib diisi.' : null,
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _password,
        enabled: !_memuat,
        obscureText: true,
        textInputAction: TextInputAction.done,
        onFieldSubmitted: (_) { if (!_memuat) _masuk(); },
        decoration: const InputDecoration(labelText: 'Kata sandi', prefixIcon: Icon(Icons.lock_outline)),
        validator: (value) => value == null || value.isEmpty ? 'Kata sandi wajib diisi.' : null,
      ),
      if (_error != null) Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Text(_error!, style: const TextStyle(color: Color(0xFF9C3027))),
      ),
      const SizedBox(height: 24),
      FilledButton(
        onPressed: _memuat ? null : _masuk,
        child: Text(_memuat ? 'Memeriksa akun…' : 'Masuk'),
      ),
      const SizedBox(height: 24),
      const Text('Belum punya akun? Hubungi guru pengampu.',
        textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: Color(0xFF68736D))),
      const SizedBox(height: 32),
      const Text('SIMULASI EDUKASI • BUKAN PANDUAN MERACIK OBAT',
        textAlign: TextAlign.center, style: TextStyle(fontSize: 9, letterSpacing: 1, color: Color(0xFF68736D))),
    ])),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(child: LayoutBuilder(builder: (context, constraints) {
      final lebar = constraints.maxWidth >= 850;
      return SingleChildScrollView(
        padding: EdgeInsets.all(lebar ? 32 : 16),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minHeight: lebar && constraints.maxHeight > 64
                ? constraints.maxHeight - 64
                : 0,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1160),
              child: lebar
                  ? Row(children: [
                      Expanded(child: _sampul(true)),
                      const SizedBox(width: 40),
                      Expanded(child: _formulir()),
                    ])
                  : Column(children: [_sampul(false), _formulir()]),
            ),
          ),
        ),
      );
    })),
  );
}
