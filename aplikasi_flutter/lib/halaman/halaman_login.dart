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
  final _email = TextEditingController(text: 'siswa@racikquest.test');
  final _password = TextEditingController(text: 'password');
  final _api = LayananApi();
  bool _memuat = false;

  Future<void> _login() async {
    setState(() => _memuat = true);
    try {
      final hasil = await _api.login(_email.text.trim(), _password.text);
      PenggunaAktif.data = Map<String, dynamic>.from(hasil['pengguna']);
      if (!mounted) {
        return;
      }
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => PenggunaAktif.role == 'admin'
              ? const HalamanDashboardAdmin()
              : const HalamanDashboardSiswa(),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) {
        setState(() => _memuat = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(26),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF13A085), Color(0xFF0B6E68)],
                      ),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.medication_liquid,
                          size: 82,
                          color: Colors.white,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'RacikQuest',
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Petualangan kuis racik obat dummy untuk belajar alat, bahan, urutan kerja, dan etiket simulasi.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _email,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      filled: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Kata sandi',
                      filled: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: _memuat ? null : _login,
                    icon: _memuat
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.login),
                    label: Text(_memuat ? 'Memeriksa...' : 'Masuk'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Akun dummy: siswa@racikquest.test / admin@racikquest.test, sandi: password',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      Chip(label: Text('Kuis beruntun')),
                      Chip(label: Text('Badge')),
                      Chip(label: Text('Leaderboard')),
                      Chip(label: Text('Riwayat skor')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
