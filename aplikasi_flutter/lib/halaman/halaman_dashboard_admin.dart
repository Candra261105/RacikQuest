import 'package:flutter/material.dart';

import '../data/layanan_api.dart';
import '../model/pengguna_aktif.dart';
import 'halaman_login.dart';
import 'halaman_kelola_level.dart';
import 'halaman_kelola_misi.dart';
import 'halaman_kelola_siswa.dart';
import 'halaman_kelola_badge.dart';

class HalamanDashboardAdmin extends StatefulWidget {
  const HalamanDashboardAdmin({super.key});

  @override
  State<HalamanDashboardAdmin> createState() => _HalamanDashboardAdminState();
}

class _HalamanDashboardAdminState extends State<HalamanDashboardAdmin> {
  final _api = LayananApi();
  Map<String, dynamic>? _data;
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    setState(() => _memuat = true);
    try {
      _data = await _api.adminDashboard();
    } catch (_) {}
    if (mounted) setState(() => _memuat = false);
  }

  void _logout() {
    PenggunaAktif.keluar();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HalamanLogin()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Admin/Guru'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _muatData,
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      drawer: _buildDrawer(theme),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : _data == null
              ? const Center(child: Text('Gagal memuat data.'))
              : _buildBody(theme),
    );
  }

  Widget _buildDrawer(ThemeData theme) {
    return Drawer(
      child: Column(
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF13A085), Color(0xFF0B6E68)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CircleAvatar(
                  radius: 28,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.admin_panel_settings, size: 32, color: Colors.white),
                ),
                const SizedBox(height: 8),
                Text(
                  PenggunaAktif.nama,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  'Admin / Guru',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.dashboard),
            title: const Text('Dashboard'),
            selected: true,
            onTap: () => Navigator.pop(context),
          ),
          ListTile(
            leading: const Icon(Icons.layers),
            title: const Text('Kelola Level'),
            onTap: () {
              Navigator.pop(context);
              _bukaHalaman(const HalamanKelolaLevel());
            },
          ),
          ListTile(
            leading: const Icon(Icons.quiz),
            title: const Text('Kelola Misi'),
            onTap: () {
              Navigator.pop(context);
              _bukaHalaman(const HalamanKelolaMisi());
            },
          ),
          ListTile(
            leading: const Icon(Icons.people),
            title: const Text('Kelola Siswa'),
            onTap: () {
              Navigator.pop(context);
              _bukaHalaman(const HalamanKelolaSiswa());
            },
          ),
          ListTile(
            leading: const Icon(Icons.emoji_events),
            title: const Text('Kelola Badge'),
            onTap: () {
              Navigator.pop(context);
              _bukaHalaman(const HalamanKelolaBadge());
            },
          ),
          const Spacer(),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Keluar', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(context);
              _logout();
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _bukaHalaman(Widget halaman) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => halaman));
  }

  Widget _buildBody(ThemeData theme) {
    final siswa = List<dynamic>.from(_data!['siswa']);
    return RefreshIndicator(
      onRefresh: _muatData,
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Text(
            'Ringkasan Kelas',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.people,
                  label: 'Total Siswa',
                  value: '',
                  color: const Color(0xFF13A085),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.assignment_turned_in,
                  label: 'Misi Dikerjakan',
                  value: '',
                  color: const Color(0xFF0B6E68),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.layers,
                  label: 'Level',
                  value: '',
                  color: const Color(0xFF2196F3),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.emoji_events,
                  label: 'Badge',
                  value: '',
                  color: const Color(0xFFFF9800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daftar Siswa',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton.icon(
                onPressed: () => _bukaHalaman(const HalamanKelolaSiswa()),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Tambah Siswa'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...siswa.map((item) => _buildStudentCard(item)),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStudentCard(Map<String, dynamic> item) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF13A085).withAlpha(30),
          child: Text(
            (item['nama_siswa'] as String)[0].toUpperCase(),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF13A085),
            ),
          ),
        ),
        title: Text(
          item['nama_siswa'],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'Badge:   |  Level: ',
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF13A085),
              ),
            ),
            const Text('poin', style: TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}
