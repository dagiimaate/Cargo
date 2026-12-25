import 'package:cargo/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Login screen', (tester) async {
    await tester.pumpWidget(const CargoApp());
    await tester.pumpAndSettle();

    expect(find.text('«КАРГО»'), findsOneWidget);
  });
}
