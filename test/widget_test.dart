import 'package:flutter_test/flutter_test.dart';
import 'package:presensi_flutter/main.dart';
import 'package:presensi_flutter/screens/login_screen.dart';

void main() {
  testWidgets('App renders LoginScreen UI', (WidgetTester tester) async {
    await tester.pumpWidget(const PresensiApp(home: LoginScreen()));
    expect(find.text('Sistem Presensi'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}
