class PenggunaAktif {
  static Map<String, dynamic>? data;

  static int get id => data?['id'] ?? 0;
  static String get nama => data?['nama'] ?? 'Siswa';
  static String get role => data?['role'] ?? 'siswa';
  static String get nipd => data?['nipd'] ?? '';
  static String get email => data?['email'] ?? '';

  static void keluar() {
    data = null;
  }
}
