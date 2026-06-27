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

class _HalamanLoginState extends State<HalamanLogin>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  final _email = TextEditingController(text: 'admin@racikquest.test');
  final _password = TextEditingController(text: 'password');
  final _nipd = TextEditingController();
  final _api = LayananApi();
  bool _memuat = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _email.dispose();
    _password.dispose();
    _nipd.dispose();
    super.dispose();
  }

  Future<void> _loginAdmin() async {
    setState(() => _memuat = true);
    try {
      final hasil = await _api.login(_email.text.trim(), _password.text);
      PenggunaAktif.data = Map<String, dynamic>.from(hasil['pengguna']);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HalamanDashboardAdmin()),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _memuat = false);
    }
  }

  Future<void> _loginSiswa() async {
    if (_nipd.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan NIPD Anda.')),
      );
      return;
    }
    setState(() => _memuat = true);
    try {
      final hasil = await _api.loginSiswa(_nipd.text.trim());
      PenggunaAktif.data = Map<String, dynamic>.from(hasil['pengguna']);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HalamanDashboardSiswa()),
      );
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
                  const SizedBox(height: 24),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha(13),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(22),
                      child: Column(
                        children: [
                          TabBar(
                            controller: _tabController,
                            labelColor: Colors.white,
                            unselectedLabelColor: Colors.grey,
                            indicator: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF13A085), Color(0xFF0B6E68)],
                              ),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            indicatorSize: TabBarIndicatorSize.tab,
                            dividerColor: Colors.transparent,
                            tabs: const [
                              Tab(
                                icon: Icon(Icons.school),
                                text: 'Admin / Guru',
                              ),
                              Tab(
                                icon: Icon(Icons.person),
                                text: 'Siswa',
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 260,
                            child: TabBarView(
                              controller: _tabController,
                              children: [
                                _buildFormAdmin(),
                                _buildFormSiswa(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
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

  Widget _buildFormAdmin() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _email,
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.email_outlined),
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
              prefixIcon: Icon(Icons.lock_outline),
              filled: true,
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _memuat ? null : _loginAdmin,
            icon: _memuat
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.login),
            label: Text(_memuat ? 'Memeriksa...' : 'Masuk sebagai Admin/Guru'),
          ),
          const SizedBox(height: 8),
          const Text(
            'Demo: admin@racikquest.test / password',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildFormSiswa() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.person_outline, size: 48, color: Color(0xFF13A085)),
          const SizedBox(height: 12),
          TextField(
            controller: _nipd,
            decoration: const InputDecoration(
              labelText: 'NIPD',
              hintText: 'Masukkan NIPD Anda',
              prefixIcon: Icon(Icons.badge_outlined),
              filled: true,
              border: OutlineInputBorder(),
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 20, letterSpacing: 2),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _memuat ? null : _loginSiswa,
            icon: _memuat
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.login),
            label: Text(_memuat ? 'Memeriksa...' : 'Masuk sebagai Siswa'),
          ),
          const SizedBox(height: 8),
          const Text(
            'Demo: 1234567890',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
