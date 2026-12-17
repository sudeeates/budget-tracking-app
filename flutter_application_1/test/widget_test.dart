import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/main.dart';

void main() {
  testWidgets('Giris ekrani acilir', (WidgetTester tester) async {
    await tester.pumpWidget(const AkilliButceUygulamasi());

    expect(find.text('Akıllı Harcama & Bütçe'), findsOneWidget);
  });
}