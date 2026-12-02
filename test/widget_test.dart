import 'package:flutter_test/flutter_test.dart';
import 'package:kost_app/main.dart';

void main() {
  testWidgets('Menampilkan halaman Login jika token kosong', (tester) async {
    await tester.pumpWidget(const MyApp(token: null));
    expect(find.text('Login Admin'), findsOneWidget);
  });
}
