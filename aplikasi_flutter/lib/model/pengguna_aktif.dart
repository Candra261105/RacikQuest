class PenggunaAktif {
  static Map<String, dynamic>? data;

  static int get id => data?['id'] ?? 0;
  static String get nama => data?['nama'] ?? 'Siswa';
  static String get role => data?['role'] ?? 'siswa';

  static void keluar() {
    data = null;
  }
}
