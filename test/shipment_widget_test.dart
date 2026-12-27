import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cargo/models/shipment.dart';
import 'package:cargo/widgets/shipment_info_card.dart';

void main() {
  final item = Shipment(
    id: '1',
    ownerUid: 'user1',
    ownerName: 'Test',
    ownerPhone: '99112233',
    code: 'MN20261234',
    description: 'Өвлийн гутал',
    createdAt: DateTime(2026, 12, 27),
  );

  testWidgets('Ачааны трак код болон тайлбар харагдах', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ShipmentInfoCard(item: item)),
      ),
    );

    expect(find.text('MN20261234'), findsOneWidget);
    expect(find.text('Өвлийн гутал'), findsOneWidget);
  });

  testWidgets('Админ ачааны эзний мэдээллийг харах', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ShipmentInfoCard(item: item, isAdmin: true)),
      ),
    );

    expect(find.textContaining('99112233'), findsOneWidget);
  });

  testWidgets('Хэрэглэгчийн картанд эзний утас харагдахгүй', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: ShipmentInfoCard(item: item)),
      ),
    );

    expect(find.textContaining('99112233'), findsNothing);
  });
}
