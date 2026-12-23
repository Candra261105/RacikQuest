import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:racikquest/main.dart';

void main() {
  testWidgets('Login tidak mengisi kredensial demo secara otomatis', (tester) async {
    await tester.pumpWidget(const AplikasiRacikQuest());
    expect(find.text('admin@racikquest.test'), findsNothing);
    expect(find.text('password'), findsNothing);
  });

  testWidgets('Form siswa meminta kata sandi dan muat di layar kecil', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const AplikasiRacikQuest());
    await tester.ensureVisible(find.text('Siswa'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Siswa'));
    await tester.pumpAndSettle();
    final fields = tester.widgetList<EditableText>(find.byType(EditableText));
    expect(fields.where((field) => field.obscureText), isNotEmpty);
    expect(tester.takeException(), isNull);
  });
}
