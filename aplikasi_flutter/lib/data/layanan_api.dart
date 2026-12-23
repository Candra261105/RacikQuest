import 'dart:convert';

import 'package:http/http.dart' as http;

class LayananApi {
  LayananApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;
  static String? _token;
  static const String alamatApi = String.fromEnvironment(
    'ALAMAT_API',
    defaultValue: 'http://127.0.0.1:8000/api',
  );

  Future<dynamic> _request(String method, String jalur, [Map<String, dynamic>? data]) async {
    final request = http.Request(method, Uri.parse('$alamatApi$jalur'));
    request.headers.addAll({
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    });
    if (data != null) request.body = jsonEncode(data);
    final response = await _client.send(request)
        .then(http.Response.fromStream).timeout(const Duration(seconds: 20));
    return _bacaJson(response);
  }

  Future<dynamic> _ambil(String path) => _request('GET', path);
  Future<dynamic> _kirim(String path, Map<String, dynamic> data) => _request('POST', path, data);
  Future<dynamic> _perbarui(String path, Map<String, dynamic> data) => _request('PUT', path, data);
  Future<dynamic> _hapus(String path) => _request('DELETE', path);

  dynamic _bacaJson(http.Response tanggapan) {
    dynamic isi;
    try {
      isi = tanggapan.body.isEmpty ? null : jsonDecode(tanggapan.body);
    } on FormatException {
      throw Exception('Respons server tidak valid. Coba lagi.');
    }
    if (tanggapan.statusCode >= 400) {
      if (tanggapan.statusCode == 401) _token = null;
      if (tanggapan.statusCode >= 500) throw Exception('Layanan sedang bermasalah. Coba lagi.');
      final pesan = isi is Map
          ? isi['pesan'] ?? isi['message']
          : 'Terjadi kesalahan API';
      throw Exception(pesan);
    }
    return isi;
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    _token = null;
    final result = Map<String, dynamic>.from(
      await _kirim('/login', {'email': email, 'password': password}),
    );
    _token = result['token'] as String;
    return result;
  }

  Future<Map<String, dynamic>> loginSiswa(String nipd, String password) async {
    _token = null;
    final result = Map<String, dynamic>.from(
      await _kirim('/login-siswa', {'nipd': nipd, 'password': password}),
    );
    _token = result['token'] as String;
    return result;
  }

  Future<void> logout() async {
    await _kirim('/logout', {});
    _token = null;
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
  Future<int> mulaiMisi(int id) async =>
      (await _kirim('/mission/$id/start', {}))['attempt_id'] as int;

  Future<Map<String, dynamic>> submitJawaban({
    required int userId,
    required int missionId,
    required int attemptId,
    required List<int> jawaban,
    required int waktuPengerjaan,
  }) async {
    return Map<String, dynamic>.from(
      await _kirim('/submit-answer', {
        'user_id': userId,
        'mission_id': missionId,
        'attempt_id': attemptId,
        'jawaban': jawaban,
        'waktu_pengerjaan': waktuPengerjaan,
      }),
    );
  }

  Future<List<dynamic>> adminLevels() async =>
      List<dynamic>.from(await _ambil('/admin/levels'));
  Future<Map<String, dynamic>> adminSimpanLevel(Map<String, dynamic> data) async =>
      Map<String, dynamic>.from(await _kirim('/admin/levels', data));
  Future<Map<String, dynamic>> adminDetailLevel(int id) async =>
      Map<String, dynamic>.from(await _ambil('/admin/levels/$id'));
  Future<Map<String, dynamic>> adminPerbaruiLevel(int id, Map<String, dynamic> data) async =>
      Map<String, dynamic>.from(await _perbarui('/admin/levels/$id', data));
  Future<void> adminHapusLevel(int id) async =>
      await _hapus('/admin/levels/$id');

  Future<List<dynamic>> adminMissions() async =>
      List<dynamic>.from(await _ambil('/admin/missions'));
  Future<Map<String, dynamic>> adminSimpanMisi(Map<String, dynamic> data) async =>
      Map<String, dynamic>.from(await _kirim('/admin/missions', data));
  Future<Map<String, dynamic>> adminDetailMisi(int id) async =>
      Map<String, dynamic>.from(await _ambil('/admin/missions/$id'));
  Future<Map<String, dynamic>> adminPerbaruiMisi(int id, Map<String, dynamic> data) async =>
      Map<String, dynamic>.from(await _perbarui('/admin/missions/$id', data));
  Future<void> adminHapusMisi(int id) async =>
      await _hapus('/admin/missions/$id');

  Future<List<dynamic>> adminStudents() async =>
      List<dynamic>.from(await _ambil('/admin/students'));
  Future<Map<String, dynamic>> adminSimpanSiswa(Map<String, dynamic> data) async =>
      Map<String, dynamic>.from(await _kirim('/admin/students', data));
  Future<Map<String, dynamic>> adminDetailSiswa(int id) async =>
      Map<String, dynamic>.from(await _ambil('/admin/students/$id'));
  Future<Map<String, dynamic>> adminPerbaruiSiswa(int id, Map<String, dynamic> data) async =>
      Map<String, dynamic>.from(await _perbarui('/admin/students/$id', data));
  Future<void> adminHapusSiswa(int id) async =>
      await _hapus('/admin/students/$id');

  Future<List<dynamic>> adminBadges() async =>
      List<dynamic>.from(await _ambil('/admin/badges'));
  Future<Map<String, dynamic>> adminSimpanBadge(Map<String, dynamic> data) async =>
      Map<String, dynamic>.from(await _kirim('/admin/badges', data));
  Future<Map<String, dynamic>> adminDetailBadge(int id) async =>
      Map<String, dynamic>.from(await _ambil('/admin/badges/$id'));
  Future<Map<String, dynamic>> adminPerbaruiBadge(int id, Map<String, dynamic> data) async =>
      Map<String, dynamic>.from(await _perbarui('/admin/badges/$id', data));
  Future<void> adminHapusBadge(int id) async =>
      await _hapus('/admin/badges/$id');

  Future<List<dynamic>> adminAllMissions() async =>
      List<dynamic>.from(await _ambil('/admin/all-missions'));
}
