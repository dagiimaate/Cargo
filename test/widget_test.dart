import 'package:cargo/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Нэвтрэх дэлгэц харагдана', (tester) async {
    await tester.pumpWidget(const CargoApp());
    await tester.pumpAndSettle();

    expect(find.text('КАРГО'), findsOneWidget);
    expect(find.text('Шинээр бүртгүүлэх'), findsOneWidget);
  });
}
