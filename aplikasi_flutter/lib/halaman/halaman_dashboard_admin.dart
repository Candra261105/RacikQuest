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

  Future<void> _logout() async {
    try {
      await _api.logout();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logout belum berhasil. Periksa koneksi lalu coba lagi.')),
        );
      }
      return;
    }
    if (!mounted) return;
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
            decoration: const BoxDecoration(color: Color(0xFF164D43)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.science_outlined, size: 34, color: Color(0xFFFFB78E)),
                const SizedBox(height: 10),
                Text(
                  PenggunaAktif.nama,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Text(
                  'Admin / Guru',
                  style: TextStyle(color: Color(0xFFC9DDD2), fontSize: 13),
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
                  icon: Icons.people_outline,
                  label: 'Total Siswa',
                  value: '${_data!['jumlah_siswa']}',
                  color: const Color(0xFF164D43),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.assignment_turned_in_outlined,
                  label: 'Percobaan Misi',
                  value: '${_data!['jumlah_misi_dikerjakan']}',
                  color: const Color(0xFFB94919),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.layers_outlined,
                  label: 'Level',
                  value: '${_data!['jumlah_level']}',
                  color: const Color(0xFF164D43),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.emoji_events_outlined,
                  label: 'Badge',
                  value: '${_data!['jumlah_badge']}',
                  color: const Color(0xFFB94919),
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
          if (siswa.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Text('Belum ada siswa terdaftar.', textAlign: TextAlign.center),
            )
          else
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
    final nama = '${item['nama_siswa'] ?? 'Siswa'}';
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFE4EEE7),
          child: Text(
            nama.isNotEmpty ? nama[0].toUpperCase() : '?',
            style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF164D43)),
          ),
        ),
        title: Text(nama, style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(
          '${item['badge'] ?? 'Racik Pemula'} • ${item['misi_selesai'] ?? 0} misi • ${item['level_terakhir'] ?? 'Belum mulai'}',
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '${item['total_skor'] ?? 0}',
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Color(0xFFB94919),
              ),
            ),
            const Text('poin', style: TextStyle(fontSize: 11, color: Color(0xFF6D776F))),
          ],
        ),
      ),
    );
  }
}
