import 'package:flutter_test/flutter_test.dart';

import 'package:cargo/core/rules.dart';
import 'package:cargo/models/shipment.dart';
import 'package:cargo/providers/auth_provider.dart';
import 'package:cargo/providers/shipment_provider.dart';

void main() {
  group('Үнэ тооцоолох', () {
    test('Оюутны кодоор тариф зөв бодогдох', () {
      expect(rate, 2900);
    });

    test('3 кг ачааны үнэ 8700 төгрөг байх', () {
      expect(price(3), 8700);
    });

    test('Доод төлбөр 3000 төгрөг байх', () {
      expect(price(0.5), 3000);
    });

    test('Үнийг бүхэл төгрөгт дугуйлах', () {
      expect(price(1.234), 3579);
    });

    test('Сөрөг жинд алдаа өгөх', () {
      expect(() => price(-1), throwsArgumentError);
    });
  });

  group('Утасны дугаар шалгах', () {
    test('Зөв утасны дугаар', () {
      expect(validPhone('99112233'), isTrue);
    });

    test('8 оронтой биш дугаар', () {
      expect(validPhone('991122'), isFalse);
    });

    test('Буруу цифрээр эхэлсэн дугаар', () {
      expect(validPhone('12345678'), isFalse);
    });
  });

  group('Нууц үг шалгах', () {
    test('6 тэмдэгттэй нууц үг зөв байх', () {
      expect(validPassword('abc123'), isTrue);
    });

    test('6-аас цөөн тэмдэгттэй нууц үг', () {
      expect(validPassword('12345'), isFalse);
    });
  });

  group('Трак код шалгах', () {
    test('Зөв трак код', () {
      expect(validTrackingCode('MN20261234'), isTrue);
    });

    test('Богино трак код', () {
      expect(validTrackingCode('MN123'), isFalse);
    });

    test('Тусгай тэмдэгттэй трак код', () {
      expect(validTrackingCode('MN2026@123'), isFalse);
    });

    test('Трак кодыг том үсэг болгох', () {
      expect(normalizeCode('mn20261234'), 'MN20261234');
    });
  });

  group('Ачааны жин шалгах', () {
    test('Зөв жин', () {
      expect(validWeight(2.5), isTrue);
      expect(validWeight(1000), isTrue);
    });

    test('Зөвшөөрөгдөх хэмжээнээс хэтэрсэн жин', () {
      expect(validWeight(1001), isFalse);
      expect(validWeight(0), isFalse);
    });
  });

  group('Ачааны төлөв шалгах', () {
    final item = Shipment(
      id: '1',
      ownerUid: 'user1',
      ownerName: 'Test',
      ownerPhone: '99112233',
      code: 'MN20261234',
      description: 'Гутал',
      createdAt: DateTime(2026, 12, 27),
    );

    test('Шинэ ачаа Бүртгэсэн төлөвтэй байх', () {
      expect(item.stage, Stage.registered);
    });

    test('Бүртгэсэн ачааг засах боломжтой', () {
      expect(item.canEdit, isTrue);
    });

    test('Агуулахад ирсэн ачааг засах боломжгүй', () {
      final updated = item.copyWith(stage: Stage.warehouse);

      expect(updated.canEdit, isFalse);
    });

    test('Олгосон ачааг засах боломжгүй', () {
      final updated = item.copyWith(stage: Stage.delivered);

      expect(updated.canEdit, isFalse);
    });

    test('Ачааны төлөвийн дараалал зөв байх', () {
      expect(Stage.values, [
        Stage.registered,
        Stage.warehouse,
        Stage.transit,
        Stage.arrived,
        Stage.delivered,
      ]);
    });
  });

  group('Хэрэглэгчийн эрх шалгах', () {
    test('Нэвтрээгүй хэрэглэгч админ эрхгүй байх', () {
      final auth = AuthProvider();
      addTearDown(auth.dispose);

      expect(auth.isLoggedIn, isFalse);
      expect(auth.isAdmin, isFalse);
    });

    test('Энгийн хэрэглэгч админ эрхгүй байх', () {
      final auth = AuthProvider();
      addTearDown(auth.dispose);

      auth.uid = 'user1';
      auth.role = Role.customer;

      expect(auth.isLoggedIn, isTrue);
      expect(auth.isAdmin, isFalse);
    });

    test('Админ эрхийг зөв таних', () {
      final auth = AuthProvider();
      addTearDown(auth.dispose);

      auth.uid = 'admin1';
      auth.role = Role.admin;

      expect(auth.isAdmin, isTrue);
    });

    test('Хэрэглэгч ачааны төлөв өөрчлөх эрхгүй', () async {
      final auth = AuthProvider();
      final provider = ShipmentProvider(auth);

      addTearDown(auth.dispose);
      addTearDown(provider.dispose);

      auth.uid = 'user1';
      auth.role = Role.customer;

      final item = Shipment(
        id: '1',
        ownerUid: 'user1',
        ownerPhone: '99112233',
        code: 'MN20261234',
        description: 'Гутал',
        createdAt: DateTime(2026, 12, 27),
      );

      final result = await provider.change(item);

      expect(result, 'Админ эрх шаардлагатай');
    });

    test('Админ ачаа нэмэх эрхгүй', () async {
      final auth = AuthProvider();
      final provider = ShipmentProvider(auth);

      addTearDown(auth.dispose);
      addTearDown(provider.dispose);

      auth.uid = 'admin1';
      auth.role = Role.admin;

      final result = await provider.addShipment('MN20261234', 'Гутал');

      expect(result, 'Ачаа бүртгэх эрхгүй байна');
    });
  });
}
