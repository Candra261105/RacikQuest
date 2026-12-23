import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:racikquest/data/layanan_api.dart';

void main() {
  test('Token hasil login dipakai untuk membaca level terlindungi', () async {
    await http.runWithClient(() async {
      final api = LayananApi();
      await api.login('dummy@example.test', 'DummyOnly123!');
      expect(await api.levels(), [
        {'id': 1, 'nama_level': 'Level dummy'},
      ]);
    }, () => MockClient((request) async {
      if (request.url.path.endsWith('/login')) {
        return http.Response('{"token":"dummy-token","pengguna":{"id":1,"role":"siswa"}}', 200);
      }
      return request.headers['Authorization'] == 'Bearer dummy-token'
          ? http.Response('[{"id":1,"nama_level":"Level dummy"}]', 200)
          : http.Response('{"message":"Unauthenticated"}', 401);
    }));
  });
}
