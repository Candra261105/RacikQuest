import 'package:flutter_test/flutter_test.dart';
import 'package:racikquest/main.dart';

void main() {
  testWidgets('Halaman login RacikQuest tampil', (WidgetTester tester) async {
    await tester.pumpWidget(const AplikasiRacikQuest());

    expect(find.text('RacikQuest'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
