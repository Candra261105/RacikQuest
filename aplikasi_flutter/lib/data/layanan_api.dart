import 'dart:convert';

import 'package:http/http.dart' as http;

class LayananApi {
  static const String alamatApi = String.fromEnvironment(
    'ALAMAT_API',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  Future<dynamic> _ambil(String jalur) async {
    final tanggapan = await http.get(Uri.parse('$alamatApi$jalur'));
    return _bacaJson(tanggapan);
  }

  Future<dynamic> _kirim(String jalur, Map<String, dynamic> data) async {
    final tanggapan = await http.post(
      Uri.parse('$alamatApi$jalur'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data),
    );
    return _bacaJson(tanggapan);
  }

  dynamic _bacaJson(http.Response tanggapan) {
    final isi = tanggapan.body.isEmpty ? null : jsonDecode(tanggapan.body);
    if (tanggapan.statusCode >= 400) {
      final pesan = isi is Map
          ? isi['pesan'] ?? isi['message']
          : 'Terjadi kesalahan API';
      throw Exception(pesan);
    }
    return isi;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    return Map<String, dynamic>.from(
      await _kirim('/login', {'email': email, 'password': password}),
    );
  }

  Future<Map<String, dynamic>> dashboardSiswa(int userId) async =>
      Map<String, dynamic>.from(await _ambil('/student/dashboard/$userId'));
  Future<Map<String, dynamic>> progressSiswa(int userId) async =>
      Map<String, dynamic>.from(await _ambil('/student/progress/$userId'));
  Future<List<dynamic>> levels() async =>
      List<dynamic>.from(await _ambil('/levels'));
  Future<List<dynamic>> missions(int levelId) async =>
      List<dynamic>.from(await _ambil('/missions/$levelId'));
  Future<Map<String, dynamic>> mission(int id) async =>
      Map<String, dynamic>.from(await _ambil('/mission/$id'));
  Future<List<dynamic>> history(int userId) async =>
      List<dynamic>.from(await _ambil('/history/$userId'));
  Future<List<dynamic>> leaderboard() async =>
      List<dynamic>.from(await _ambil('/leaderboard'));
  Future<Map<String, dynamic>> adminDashboard() async =>
      Map<String, dynamic>.from(await _ambil('/admin/dashboard'));
  Future<Map<String, dynamic>> seedDemo() async =>
      Map<String, dynamic>.from(await _kirim('/seed-demo', {}));

  Future<Map<String, dynamic>> submitJawaban({
    required int userId,
    required int missionId,
    required List<int> jawaban,
    required int waktuPengerjaan,
  }) async {
    return Map<String, dynamic>.from(
      await _kirim('/submit-answer', {
        'user_id': userId,
        'mission_id': missionId,
        'jawaban': jawaban,
        'waktu_pengerjaan': waktuPengerjaan,
      }),
    );
  }
}
