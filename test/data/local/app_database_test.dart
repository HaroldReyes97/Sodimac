import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:sodimac/data/local/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  test('guardado en carrito: inserta y actualiza cantidad', () async {
    await db.upsertCartItem(
      productId: 'sku-1',
      displayName: 'Martillo',
      unitPrice: 45000,
      imageUrl: 'https://example.com/m.jpg',
    );

    var rows = await db.allCartItems();
    expect(rows, hasLength(1));
    expect(rows.single.quantity, 1);

    await db.upsertCartItem(
      productId: 'sku-1',
      displayName: 'Martillo',
      unitPrice: 50000,
    );
    rows = await db.allCartItems();
    expect(rows.single.quantity, 2);
    expect(rows.single.unitPrice, 50000);
  });

  test('consulta inválida falla al leer', () async {
    await expectLater(
      db.customSelect('SELECT * FROM tabla_que_no_existe').get(),
      throwsA(anything),
    );
  });
}
